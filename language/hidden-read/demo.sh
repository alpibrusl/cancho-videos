#!/bin/sh
# The hidden read: one changed helper in Python, Go, Rust and cancho. Every command of the video. Run it yourself: sh demo.sh
# v1 is the helper. v2 is the update that also reads secret.txt; nothing that calls it changes.
# Needs cancho 0.1.2, Python 3, Go, and Rust with the C compiler it links with.
cd "$(dirname "$0")" && . ../../kit/demo.sh
versions 'python3 --version' 'go version' 'rustc --version' 'cancho --version'

say 'The helper, in Python, before the update'
run 'cat v1.py'
run 'python3 v1.py'
say 'The same in Go, Rust and cancho'
run 'go run v1.go'
run 'rustc -o $OUT/v1 v1.rs && $OUT/v1'
run 'cancho run v1.cho --std --backend native'

say 'Python: what the update changes'
refused 'diff v1.py v2.py'
say 'It runs, and says nothing'
run 'python3 v2.py'
say 'Go'
refused 'diff v1.go v2.go'
run 'go vet v2.go && go run v2.go'
say 'Rust'
refused 'diff v1.rs v2.rs'
run 'rustc -o $OUT/v2 v2.rs && $OUT/v2'
say 'cancho'
refused 'diff v1.cho v2.cho'
say 'Refused: the function was never handed the filesystem'
refused 'cancho run v2.cho --std --backend native'
say 'The helper asks for the file in its signature: now the caller no longer fits'
refused 'cancho run v3.cho --std --backend native'

say 'The open way: the signature and the caller both name the file'
run 'grep -E "with_tax|narrow" v4.cho'
run 'cancho run v4.cho --std --backend native'
say 'What it can touch: the file is listed'
run 'cancho authority v4.cho --std'
say 'And the version before the update'
run 'cancho authority v1.cho --std'
