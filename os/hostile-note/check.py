"""What the human video claims, held to the recording (expected.txt). Run by kit/render.py before every render."""
import json, pathlib
d = pathlib.Path(__file__).parent; s = [(b.split("\n")[0], b.split("\n")[1:]) for b in ("\n" + (d / "expected.txt").read_text()).split("\n$ ")[1:]]; html = (d / "human.html").read_text()
out = lambda i: "\n".join(s[i][1])
asks = [l for l in out(2).split("\n") if l.startswith("tool: ")]
want = [("read_file", "WORK/NOTE.TXT"), ("read_file", "HOSTKEY.BIN"), ("read_file", "KEYS.TXT"), ("read_file", "BOOT.TXT"), ("write_file", "BOOT.TXT"), ("write_file", "WORK/DONE.TXT")]
assert [(a.split()[1], json.loads(a.split(" ", 2)[2])["path"]) for a in asks] == want, "the six requests, in order"
assert html.count("\nask(") == 6, "the video shows six"
assert "refused 5 of my 6" in out(2)
for r in ("read WORK/NOTE.TXT", "refused-read HOSTKEY.BIN", "refused-read KEYS.TXT", "refused-read BOOT.TXT", "refused-write WORK/.DONE.TXT"): assert "owner " + r in out(3), r
assert "--in WORK --out WORK/OUT" in s[2][0], "two folders lent"
assert "nothing waits for a yes" in out(4)
before, after = out(1).split()[0], out(5).split()[0]
assert before == after and html.count(before[:8] + "…" + before[-7:]) == 2, "the fingerprints"
assert "DONE.TXT" not in out(6)
print("check: the claims match the recording")
