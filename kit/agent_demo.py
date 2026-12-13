"""agent_demo.py <cast> <out stem> <title>   ->  <stem>.json and <stem>.md
The agent's version of a recorded demo: every command with its whole output, nothing shortened, read out of the asciinema recording."""
import json, re, sys
cast, stem, title = sys.argv[1:4]
lines = open(cast).read().splitlines(); head = json.loads(lines[0])
raw = "".join(e[2] for e in map(json.loads, lines[1:]) if e[1] == "o")
raw = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", raw).replace("\r", "")
steps, notes, cur = [], [], None
for l in raw[raw.index("\n# ") + 1:].split("\n"):
    if l.startswith("# "): notes.append(l[2:]); cur = None
    elif l.startswith("$ "): cur = {"why": " ".join(notes), "command": l[2:], "output": []}; steps.append(cur); notes = []
    elif cur is not None and l.strip(): cur["output"].append(l)
demo = {"schema": "cancho-demo.v1", "title": title, "recorded_unix": head["timestamp"], "source": cast.split("/")[-1], "steps": steps, "closing": " ".join(notes)}
json.dump(demo, open(stem + ".json", "w"), indent=1, ensure_ascii=False)
with open(stem + ".md", "w") as f:
    f.write(f"# {title}\n\nEvery command and its complete output, extracted from `{demo['source']}`. The same data: `{stem.split('/')[-1]}.json`.\n")
    for i, s in enumerate(steps, 1): f.write(f"\n## {i}. {s['why'] or 'Then'}\n\n```\n$ {s['command']}\n" + "\n".join(s["output"]) + "\n```\n")
    f.write(f"\n{demo['closing']}\n")
print(len(steps), "steps")
