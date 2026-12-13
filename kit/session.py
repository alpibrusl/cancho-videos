"""session.py <video folder>   runs steps.json on camera. Not called by hand: kit/record_terminal.sh records it with asciinema.
Every command is run by the shell in this very terminal as soon as it is typed; only the typing, the grey lines and the "exit" line are this script's."""
import json, os, pathlib, subprocess, sys, tempfile, time
d = pathlib.Path(sys.argv[1]); spec = json.load(open(d / "steps.json"))
# "install": the steps install cancho themselves, into an empty home; otherwise CANCHO is the compiler
home = tempfile.mkdtemp() if spec.get("install") else None
bins = home + "/.local/bin" if home else tempfile.mkdtemp()
if not home: os.symlink(os.path.abspath(os.environ["CANCHO"]), bins + "/cancho")
env = dict(os.environ, PATH=bins + ":" + os.environ["PATH"], BUILD=tempfile.mkdtemp())
if home: env["HOME"] = home
w = lambda s: (sys.stdout.write(s), sys.stdout.flush())
def step(why, command, want=0):
    w(f"\x1b[2m# {why}\x1b[0m\r\n"); time.sleep(min(2.2, .5 + .03 * len(why))); w("\x1b[1;34m$\x1b[0m ")
    for c in command: w(c); time.sleep(.028)
    time.sleep(.35); w("\r\n")
    out = subprocess.run(command, shell=True, cwd=d / "source", env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    w(out.stdout.replace("\n", "\r\n"))
    if out.returncode: w(f"\x1b[2mexit {out.returncode}\x1b[0m\r\n")
    time.sleep(min(6, 1.3 + .32 * out.stdout.count("\n"))); w("\r\n")
    if out.returncode != want: sys.exit(f"not the expected exit: {command}")
if not home: step("the versions", "; ".join(spec["versions"]))
for s in spec["steps"]: step(s["why"], s["command"], s.get("exit", 0))
time.sleep(1.5)
