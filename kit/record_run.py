"""record_run.py <video folder>   runs steps.json in source/ for real, and writes agent.json, agent.md and run.js
steps.json: {"title","intro","note","files":[...],"versions":[cmd...],"steps":[{"id","why","command","exit":0}]}
A step whose exit status is not the expected one stops everything. CANCHO names the compiler to use as `cancho`; the commands on
screen are the commands that ran. run.js hands the same data to human.html, so the video shows files and output, never a retyped copy."""
import json, os, pathlib, subprocess, sys, tempfile, time
d = pathlib.Path(sys.argv[1]); src = d / "source"; spec = json.load(open(d / "steps.json"))
# "install": the steps install cancho themselves, into an empty home; otherwise CANCHO is the compiler
home = tempfile.mkdtemp() if spec.get("install") else None
bins = home + "/.local/bin" if home else tempfile.mkdtemp()
if not home: os.symlink(os.path.abspath(os.environ["CANCHO"]), bins + "/cancho")
env = dict(os.environ, PATH=bins + ":" + os.environ["PATH"], BUILD=tempfile.mkdtemp())
if home: env["HOME"] = home
def run(c):
    r = subprocess.run(c, shell=True, cwd=src, env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return (r.stdout.replace(home, "$HOME") if home else r.stdout).rstrip("\n"), r.returncode
demo = {"schema": "cancho-demo.v1", "title": spec["title"], "intro": spec["intro"], "recorded_unix": int(time.time()), "note": spec["note"],
        "versions": [], "files": {f: (src / f).read_text() for f in spec["files"]}, "steps": []}
for s in spec["steps"]:
    out, code = run(s["command"])
    assert code == s.get("exit", 0), (s["command"], code, out)
    demo["steps"].append({"id": s["id"], "why": s["why"], "command": s["command"], "exit": code, "output": out.split("\n") if out else []})
demo["versions"] = [run(v)[0].split("\n")[0] for v in spec["versions"]]
(d / "agent.json").write_text(json.dumps(demo, indent=1, ensure_ascii=False) + "\n")
(d / "run.js").write_text("const RUN=" + json.dumps(demo, ensure_ascii=False) + ";\nconst STEP=id=>RUN.steps.find(s=>s.id===id);\n")
m = [f"# {demo['title']}", demo["intro"], "Recorded with " + "; ".join(demo["versions"]) + ". The same data: `agent.json`.", "## Files"]
m += [f"`{f}`\n\n```\n{t}```" for f, t in demo["files"].items()] + ["## Run"]
m += [f"### {i}. {s['why']}\n\n```\n$ {s['command']}\n" + "\n".join(s["output"] + [f"[exit {s['exit']}]"]) + "\n```" for i, s in enumerate(demo["steps"], 1)]
(d / "agent.md").write_text("\n\n".join(m + ["## Note", demo["note"]]) + "\n"); print(len(demo["steps"]), "steps recorded")
