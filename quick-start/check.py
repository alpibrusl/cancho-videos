"""The page reads its code and output from run.js; this holds the few things it says in words."""
import json, pathlib
d = pathlib.Path(__file__).parent; s = json.load(open(d / "agent.json")); st = {x["id"]: x for x in s["steps"]}; h = (d / "human.html").read_text()
assert (d / "run.js").read_text().startswith("const RUN=" + json.dumps(s, ensure_ascii=False)), "run.js is agent.json"
a = "\n".join(st["authority"]["output"]); never = a.split("never touches")[1]
assert a.split("never")[0].split() == ["performs", "io_write"] and all(x in never for x in ("filesystem", "network", "other programs", "heap"))
assert "effect-not-declared" in "\n".join(st["json"]["output"]) and st["refused"]["exit"] == 1
assert s["intro"].split("`")[1] == "curl -fsSL https://raw.githubusercontent.com/alpibrusl/cancho/main/scripts/install.sh | sh" and "alpibrusl/cancho/main/scripts/install.sh | sh" in h
print("check: the claims match the recording")
