#!/bin/sh
# CANCHO=<compiler> kit/record_terminal.sh <video folder>   ->  <folder>/source/terminal.cast, in real time
set -eu
PYTHONPATH= exec asciinema rec -q --overwrite --cols 100 --rows 24 -e TERM -c "python3 '$(dirname "$0")/session.py' '$1'" "$1/source/terminal.cast"
