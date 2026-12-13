#!/bin/sh
# What is cancho? Every command of the video. Run it yourself: sh demo.sh
# Needs cancho 0.1.2, a C compiler, Go and Rust.
cd "$(dirname "$0")" && . ../../kit/demo.sh
versions 'cancho --version' 'cc --version | head -n 1' 'go version' 'rustc --version'

say 'A whole program'
run 'cat hello.cho'
say 'It compiles to a native program'
run 'cancho build hello.cho --std --backend native -o $OUT/hello && $OUT/hello'
say 'Before you run it, ask what it can touch'
run 'cancho authority hello.cho --std'

say 'Question 1: can a function read a file and not say so? In C, Go and Rust it can'
run 'sed -n 3,8p peek.c; cc -Wall -Wextra peek.c -o $OUT/peek && $OUT/peek'
run 'sed -n 8,11p peek.go; go vet peek.go && go run peek.go'
run 'sed -n 1,4p peek.rs; rustc peek.rs -o $OUT/peek && $OUT/peek'
say 'In cancho it was never handed the files, so it cannot'
refused 'sed -n 3,9p peek.cho; cancho check peek.cho --std'

say 'Question 2: can it forget to close a file? In C and Go it can'
run 'grep -n "never closed" leak.c; cc -Wall -Wextra leak.c -o $OUT/leak && $OUT/leak'
run 'grep -n "never closed" leak.go; go vet leak.go && go run leak.go'
say 'Rust closes it for you, where the variable ends'
run 'grep -n "closes it" leak.rs; rustc leak.rs -o $OUT/leak && $OUT/leak'
say 'cancho does nothing behind your back: it asks you to close it'
refused 'cancho check leak.cho --std'
run 'diff leak.cho closed.cho; cancho run closed.cho --std --backend native'
say 'And a program that reads a file says which one'
run 'cancho authority closed.cho --std | head -n 4'
