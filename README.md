# cancho-videos

The videos of [cancho](https://cancho.dev) and what is built with it, with the code behind each one. The list, by topic: [`SERIES.md`](SERIES.md).

## Run what you saw

```sh
curl -fsSL https://raw.githubusercontent.com/alpibrusl/cancho/main/scripts/install.sh | sh -s 0.1.2
git clone https://github.com/alpibrusl/cancho-videos
sh cancho-videos/language/what-is-cancho/demo.sh
```

Each `demo.sh` is a plain shell script that shows a command, runs it and prints what it says. It writes only in a temporary folder, and its first lines say what it needs. The terminal video is a recording of that script, and nothing in it is sped up or cut. Where a board takes minutes to compile, the wait is cut, and the recording says so and how long it was.

| In a folder | What it is |
|---|---|
| `demo.sh`, and the programs beside it | the commands of the video |
| `expected.txt` | everything the script printed: the text to read, for people and agents. CI runs the script again on Linux and compares |
| `terminal.cast` | the recording ([asciinema](https://asciinema.org) plays it) |
| `human.html` | the animated video. The code and output it shows come from the files above, and it does not render if they say something else |
| `video.json` | titles, descriptions, and the cards of the terminal video |

Three videos in `os` need no board, because the system runs in QEMU, an emulator: `what-is-cancho-os`, whose `setup.sh` builds cancho-os from source and starts it, `note-in-a-container`, which uses the same `setup.sh`, and `one-yes`. The other four ran on real boards. The scripts of these five are in [cancho-os](https://github.com/alpibrusl/cancho-os):

- `hostile-note`: `demo1.sh`, on a Raspberry Pi 4
- `who-said-yes`: `demo-c.sh`, on a Raspberry Pi 4 and a Pi 5
- `two-boards` and `bad-kernel`, two parts of one recording: `demo-a.sh`, on a Raspberry Pi 4 and a Pi 5
- `one-yes`: `demo-yes.sh`, in QEMU

`data/who-did-it` and `data/lend-it` build cancho-db from source and run it beside PostgreSQL in Docker, on ports 5470 to 5473 of your computer.
`agents/one-file` builds three of cancho-tools from source.

## Make one

```sh
kit/verify.sh language/quick-start --write   # run demo.sh, keep what it prints as expected.txt
kit/record.sh language/quick-start           # the same script on camera
python3 kit/render.py language/quick-start   # both videos, into out/ (not in git)
kit/youtube.sh upload language/quick-start   # private, the terminal video first; its first lines say what it needs
```

Rendering needs Python with `playwright` (and its chromium), `ffmpeg` and `asciinema`. `render.py <video> --stills 5,18 <dir>` is a quick look.

The terminal video is the recording as it was. `COLS=84 kit/record.sh <video>` records fewer columns, so its letters are larger, and `"zoom": [["a text", 4]]` under `terminal` in `video.json` brings the line with that text close for 4 seconds when it appears.

The style for people: a hook (6 s), the title card, the story, the proof, one takeaway, and the closing card with the terminal video on its right (the YouTube end-screen element goes there: left 56%, top 35%, width 40%). Captions stay in the bottom strip, under 15 words. Green is allowed, red is refused. The top right says what the picture is: which versions, which machine, which date.

Licence EUPL-1.2, copyright Alpibru S.L. ([`LICENSE`](LICENSE)); [`THIRD_PARTY.md`](THIRD_PARTY.md) for the fonts and the picture.
