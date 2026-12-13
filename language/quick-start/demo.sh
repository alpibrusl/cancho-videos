#!/bin/sh
# cancho quick start: every command of the video. Run it yourself: sh demo.sh
# Needs curl (on macOS, also Apple's command line tools). Installs cancho 0.1.2 into a temporary home folder: yours is not touched.
cd "$(dirname "$0")" && . ../../kit/demo.sh
HOME=$OUT/home; mkdir "$HOME"; PATH=$HOME/.local/bin:$PATH; export HOME PATH

say 'Install, into an empty home folder with .local/bin on the PATH'
run 'curl -fsSL https://raw.githubusercontent.com/alpibrusl/cancho/main/scripts/install.sh | sh -s 0.1.2'
say 'A whole program'
run 'cat greet.cho'
say 'Run it'
run 'cancho run greet.cho --std --backend native'
say 'Ask what it can touch, without running it'
run 'cancho authority greet.cho --std'
say 'Now claim that greet touches nothing'
refused 'diff greet.cho silent.cho'
say 'The compiler refuses'
refused 'cancho check silent.cho --std'
say 'The same refusal, as data'
refused 'cancho check silent.cho --std --output json'
