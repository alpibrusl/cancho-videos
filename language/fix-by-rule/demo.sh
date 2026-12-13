#!/bin/sh
# Errors an agent can fix: every command of the video. Run it yourself: sh demo.sh
# draft.cho has three mistakes. fixed.cho was written beforehand: no model runs here. Needs cancho 0.1.2 (on macOS, also Apple's command line tools).
cd "$(dirname "$0")" && . ../../kit/demo.sh
versions 'cancho --version'

say 'A first draft: adds up three prices'
run 'cat draft.cho'
say 'Three mistakes, one answer. For a person:'
refused 'cancho check draft.cho --std'
say 'The same answer, for a program'
run 'cancho check draft.cho --std --output json | grep -E "rule|position"'
say 'One small change for each rule'
refused 'diff draft.cho fixed.cho'
say 'Accepted: nothing to say'
run 'cancho check fixed.cho --std'
run 'cancho run fixed.cho --std --backend native'
say 'And it still only touches the console'
run 'cancho authority fixed.cho --std | head -n 2'
