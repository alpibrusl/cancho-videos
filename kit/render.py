"""render.py <topic>/<video> [--stills t,t,... <dir>]   ->  out/<topic>/<video>-terminal.mp4, then out/<topic>/<video>.mp4 (1080p30) and .srt
         --terminal or --human renders only that one (the human one shows a picture of the terminal one, so the terminal one comes first)
Needs python playwright with chromium, and ffmpeg. What the human page shows of the run it reads from expected.txt, and it throws if something is not there.
A recording that does not hold every line of expected.txt, in order, is not rendered."""
import json, pathlib, re, subprocess, sys
from playwright.sync_api import sync_playwright
root = pathlib.Path(__file__).resolve().parent.parent
where = sys.argv[1].rstrip("/"); d = root / where; out = root / "out" / where; out.parent.mkdir(parents=True, exist_ok=True); FPS = 30
video = json.load(open(d / "video.json")); term = video["terminal"]
cast = [json.loads(l) for l in open(d / "terminal.cast")]; lo, hi = term.get("from", 0), term.get("to", cast[-1][0])
plain = lambda s: re.sub(r"/[^ ]*/home/\.local", "$HOME/.local", re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", s).replace("\r", ""))
said = plain("".join(e[2] for e in cast[1:] if e[1] == "o" and lo <= e[0] < hi)); want = (d / "expected.txt").read_text(); at = 0
for l in filter(str.strip, want.split("\n")):
    i = said.find(l, at)
    if i < 0: sys.exit(f"the recording and expected.txt differ at: {l}")
    at = i + len(l)
steps = []
for l in want.split("\n"):
    if l.startswith("$ "): steps.append({"command": l[2:], "output": [], "exit": 0})
    elif l.startswith("# "): why = l
    elif re.fullmatch(r"exit \d+", l): steps[-1]["exit"] = int(l[5:])
    elif steps and (l or steps[-1]["output"]): steps[-1]["output"].append(l)
for s in steps:
    while s["output"] and not s["output"][-1]: s["output"].pop()
versions = re.findall(r"^\$ (?:[\w-]+ (?:--)?version.*)\n(.+)", said[:said.find(steps[0]["command"])], re.M)
RUN = {"steps": steps, "versions": versions, "proof": out.with_name(out.name + "-terminal.png").as_uri(), "name": video["name"], "where": where,
       "files": {f.name: f.read_text() for f in d.iterdir() if f.suffix in (".cho", ".c", ".go", ".rs", ".py", ".txt") and f.name != "check.py"}}
ts = lambda t: "%02d:%02d:%02d,%03d" % (t // 3600, t // 60 % 60, t % 60, round(t % 1 * 1000) % 1000)
if (d / "check.py").exists(): subprocess.run([sys.executable, d / "check.py"], check=True)

def render(p, terminal):
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1920, "height": 1080}); to = out.with_name(out.name + "-terminal") if terminal else out
    errs = []; pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.add_init_script("window.RUN=" + json.dumps(RUN))
    pg.goto((root / "kit/terminal.html" if terminal else d / "human.html").as_uri())
    if terminal: pg.evaluate("([s,c])=>{begin(s,c)}", [{**term, "name": video["name"], "where": where}, {"width": term.get("width", cast[0]["width"]), "events": cast[1:]}])
    pg.evaluate("document.fonts.ready.then(()=>Promise.all([...document.images].map(i=>i.decode())))")
    assert not errs, errs
    dur = pg.evaluate("DURATION")
    if terminal: pg.evaluate("t=>seek(t)", term["picture"]); pg.screenshot(path=f"{to}.png")
    if "--stills" in sys.argv:
        for t in sys.argv[sys.argv.index("--stills") + 1].split(","):
            pg.evaluate("t=>seek(t)", float(t)); pg.screenshot(path=pathlib.Path(sys.argv[-1]) / f"still-{float(t):05.1f}.png")
        return b.close()
    caps = pg.evaluate("caps.map(c=>[c[0],c[1],c[2].replace(/<[^>]+>/g,'')])")
    if caps: pathlib.Path(f"{to}.srt").write_text("".join(f"{i}\n{ts(a)} --> {ts(z)}\n{s}\n\n" for i, (a, z, s) in enumerate(caps, 1)))
    ff = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "image2pipe", "-c:v", "mjpeg", "-r", str(FPS), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p",
        "-c:v", "libx264", "-crf", "17", "-preset", "medium", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-movflags", "+faststart", f"{to}.mp4"], stdin=subprocess.PIPE)
    for i in range(int(dur * FPS)):
        pg.evaluate("t=>seek(t)", i / FPS); ff.stdin.write(pg.screenshot(type="jpeg", quality=96))
    ff.stdin.close(); assert ff.wait() == 0 and not errs, errs
    print("rendered", f"{to}.mp4", round(dur), "s"); b.close()

with sync_playwright() as p:
    for terminal in (True, False):
        if ("--terminal" if not terminal else "--human") not in sys.argv: render(p, terminal)
