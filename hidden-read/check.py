"""The page reads its code and output from run.js, and throws if a signature changed or a result differs; this holds the rest."""
import json, pathlib
d = pathlib.Path(__file__).parent; s = json.load(open(d / "agent.json")); st = {x["id"]: x for x in s["steps"]}
assert (d / "run.js").read_text().startswith("const RUN=" + json.dumps(s, ensure_ascii=False)), "run.js is agent.json"
for k in ("py1", "go1", "rs1", "cho1", "py2", "go2", "rs2", "cho4"): assert st[k]["output"] == ["1210"] and st[k]["exit"] == 0, k   # nothing but the answer: no warning
assert "v2.cho:6" in st["cho2"]["output"][0] and "fs_read(fs" in st["cho2"]["output"][1], "refused at the read, for the missing fs"
assert "the filesystem" in "\n".join(st["auth1"]["output"]) and 'fs_read("secret.txt")' in st["auth4"]["output"][1]
print("check: the claims match the recording")
