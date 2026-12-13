#!/bin/sh
# Lend it one folder: every command of the video. Run it yourself: sh demo.sh
# Three programs print a report from the folder `reports`, chosen by whoever asks. Needs cancho 0.1.2 and Go 1.25 or newer (on macOS, also Apple's command line tools).
cd "$(dirname "$0")" && . ../../kit/demo.sh
versions 'cancho --version' 'go version'

say 'One folder with a report, and a link somebody left there. The secret is outside'
run 'ls -1 reports; readlink reports/shortcut.txt; cat secret.txt'

say 'Go, the usual way: join the folder and the name'
run 'grep -n Join join.go; go build -o $OUT/join join.go'
run '$OUT/join monday.txt'
run '$OUT/join ../secret.txt'
run '$OUT/join shortcut.txt'

say 'Go, with os.OpenRoot: the folder is opened once, and nothing outside it can be reached'
run 'grep -n OpenRoot root.go; go build -o $OUT/root root.go'
run '$OUT/root monday.txt'
refused '$OUT/root ../secret.txt'
refused '$OUT/root shortcut.txt'

say 'cancho: the function is handed one open folder, and no other way to the disk'
run 'grep -nE "^fn show|narrow|open_dir" show.cho'
run 'cancho build show.cho --std --backend native -o $OUT/show'
run '$OUT/show monday.txt'
refused '$OUT/show ../secret.txt'
refused '$OUT/show shortcut.txt'

say 'And you can ask, without reading the code: which folder?'
run 'cancho authority show.cho --std | head -n 12'
