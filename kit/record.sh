#!/bin/sh
# kit/record.sh <topic>/<video>   ->  terminal.cast beside its demo.sh: the same script, typed at a human speed, in real time
# COLS=84 kit/record.sh ...   fewer columns, so larger letters in the video
set -eu
cd "$(dirname "$0")/.."
PYTHONPATH='' exec asciinema rec -q --overwrite --cols "${COLS:-100}" --rows 24 -e TERM -c "TYPE=1 sh '$1/demo.sh'" "$1/terminal.cast"
