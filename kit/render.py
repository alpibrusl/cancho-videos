"""render.py <video folder> [--terminal] [--stills t,t,... <dir>]   ->  out/<name>.mp4 (1080p30), and .srt
Needs python playwright with chromium, and ffmpeg. Runs the folder's check.py first: a video whose claims do not match its recording is not rendered."""
import json, pathlib, re, subprocess, sys
from playwright.sync_api import sync_playwright
root = pathlib.Path(__file__).resolve().parent.parent
d = root / sys.argv[1].rstrip("/"); out = root / "out"; out.mkdir(exist_ok=True); FPS = 30
subprocess.run([sys.executable, d / "check.py"], check=True)
ts = lambda t: "%02d:%02d:%02d,%03d" % (t // 3600, t // 60 % 60, t % 60, round(t % 1 * 1000) % 1000)
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1920, "height": 1080})
    errs = []; pg.on("pageerror", lambda e: errs.append(str(e)))
    term = "--terminal" in sys.argv; name = d.name + ("-terminal" if term else "")
    pg.goto((root / "kit/terminal.html" if term else d / "human.html").as_uri())
    if term:
        # the proof has to be of the same thing: every command and output line of agent.json is in the recording
        spec = json.load(open(d / "terminal.json")); L = [json.loads(l) for l in open(d / "source" / spec["cast"])]
        raw = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", "".join(e[2] for e in L[1:] if spec.get("from", 0) <= e[0] < spec.get("to", 1e9))).replace("\r", "")
        raw = re.sub(r"/\S*/tmp\w+(?=/\.local/)", "$HOME", raw)
        at = 0
        for s in json.load(open(d / "agent.json"))["steps"]:
            for l in ["$ " + s["command"]] + s["output"]: at = raw.index(l, at) + len(l)
        pg.evaluate("([s,c])=>{begin(s,c)}", [spec, {"width": L[0]["width"], "events": L[1:]}])
    pg.evaluate("document.fonts.ready.then(()=>Promise.all([...document.images].map(i=>i.decode())))")
    assert not errs, errs
    dur = pg.evaluate("DURATION")
    if "--stills" in sys.argv:
        for t in sys.argv[sys.argv.index("--stills") + 1].split(","):
            pg.evaluate("t=>seek(t)", float(t)); pg.screenshot(path=pathlib.Path(sys.argv[-1]) / f"still-{float(t):05.1f}.png")
        sys.exit()
    caps = pg.evaluate("caps.map(c=>[c[0],c[1],c[2].replace(/<[^>]+>/g,'')])")
    if caps: (out / f"{name}.srt").write_text("".join(f"{i}\n{ts(a)} --> {ts(z)}\n{s}\n\n" for i, (a, z, s) in enumerate(caps, 1)))
    ff = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "image2pipe", "-c:v", "mjpeg", "-r", str(FPS), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p",
        "-c:v", "libx264", "-crf", "17", "-preset", "medium", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-movflags", "+faststart", out / f"{name}.mp4"], stdin=subprocess.PIPE)
    for i in range(int(dur * FPS)):
        pg.evaluate("t=>seek(t)", i / FPS); ff.stdin.write(pg.screenshot(type="jpeg", quality=96))
    ff.stdin.close(); assert ff.wait() == 0 and not errs, errs
    print("rendered", name, dur, "s")
