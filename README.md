# cancho-videos

The videos of [cancho](https://cancho.dev) and its siblings: the files, the commands and the complete output behind each one. What there is and what is next: [`SERIES.md`](SERIES.md).

Every topic is two videos, and the text behind them:

| | For people: `human.html` | The proof: `terminal.json` + the recording | For agents to read: `agent.md`, `agent.json` |
|---|---|---|---|
| What | a 60 to 90 second story, one idea per screen | the commands typed and run in a real terminal, in real time | every command and its complete output |
| Output | `out/<name>.mp4` and `.srt` | `out/<name>-terminal.mp4` | in the folder |
| Kept true by | `check.py`: the claims held to `agent.json` | every command and output line of `agent.json` has to be in the recording, in order | being the run |

In the terminal video only the typing, the grey lines and the grey `exit` line are the script's (`kit/session.py`). The cards before
and after are added. Nothing is sped up or cut inside the session; a recording that starts or ends early says so in `terminal.json` (`from`, `to`).

```sh
CANCHO=<compiler> python3 kit/record_run.py <name>    # from steps.json: runs it, writes agent.* and run.js
python3 kit/agent_demo.py <name>/source/<file>.cast <name>/agent "<title>"   # or from a terminal recording
CANCHO=<compiler> kit/record_terminal.sh <name>       # the same steps on camera
python3 kit/render.py <name> --terminal             # out/<name>-terminal.mp4
python3 kit/render.py <name>                        # out/<name>.mp4 and .srt
python3 kit/render.py <name> --stills 5,18,42 <dir>  # look before rendering
```

Needs Python with `playwright` (and its chromium), `ffmpeg` and `asciinema`.

Licence EUPL-1.2, copyright Alpibru S.L. ([`LICENSE`](LICENSE)); [`THIRD_PARTY.md`](THIRD_PARTY.md) for the fonts and the picture.

`out/` is not in git: render it.

Uploading a pair: `kit/youtube.sh` does it (private first, then `publish`); its first lines say what it needs. By hand, the terminal video first, then the human one with an end-screen video element on the picture of the
closing card (left 56%, top 35%, width 40%). The terminal video's link is also the first line of the description and a pinned comment.

Style for people: hook (6 s), title card (4 s), the story, the proof, one takeaway, closing card (9 s, the terminal video
on its right side). Cream for the story, navy and the stones for the cards; blue is what was lent, green allowed, red
refused. Captions stay in the bottom strip, under 15 words. The top right says what the picture is: a real run or a
simulation, which machine, which date, and whether the agent was a model or a script.

`kit/assets`: fonts under the SIL OFL (`OFL-*.txt`); `stones.jpg` is AI-generated (see cancho-www `THIRD_PARTY.md`).
