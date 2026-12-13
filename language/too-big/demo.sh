#!/bin/sh
# A number too big, an index too far: every command of the video. Run it yourself: sh demo.sh
# The same two small programs in C, Go, Rust and cancho. Needs cancho 0.1.2, a C compiler, Go and Rust.
cd "$(dirname "$0")" && . ../../kit/demo.sh
versions 'cancho --version' 'cc --version | head -n 1' 'go version' 'rustc --version'

say 'A price times a count. This product is too big for 64 bits. C:'
run 'grep -n "price \* count" big.c; cc -O2 -Wall -Wextra big.c -o $OUT/big && $OUT/big 250 3'
run '$OUT/big 5000000000 2000000000'
say 'Go'
run 'go run big.go 5000000000 2000000000'
say 'Rust: the build for testing stops, the build for release does not, unless you ask'
run 'rustc big.rs -o $OUT/big && $OUT/big 5000000000 2000000000 2>&1 | grep attempt'
run 'rustc -O big.rs -o $OUT/big && $OUT/big 5000000000 2000000000'
run 'rustc -O -C overflow-checks=on big.rs -o $OUT/big && $OUT/big 5000000000 2000000000 2>&1 | grep attempt'
say 'cancho: there is one kind of build, and it stops. 132 is how the system reports it'
run 'grep -n "price \* count" big.cho; cancho build big.cho --std --backend native -o $OUT/big && $OUT/big 250 3'
refused '$OUT/big 5000000000 2000000000'
say 'When you do want it to wrap around, you write that'
run 'sed "s/price \* count/wrapping_mul(price, count)/" big.cho > $OUT/wrap.cho; grep -n wrapping_mul $OUT/wrap.cho'
run 'cancho build $OUT/wrap.cho --std --backend native -o $OUT/wrap && $OUT/wrap 5000000000 2000000000'

say 'Three prices, and somebody asks for the fourth. C does not say what happens then. Here it is the PIN next to them; gcc -O2 printed 0'
run 'grep -n "pin\|4321" far.c; cc -Wall -Wextra far.c -o $OUT/far && $OUT/far 3'
say 'Go and Rust stop, and say why'
run 'go run far.go 3 2>&1 | head -n 1'
run 'rustc -O far.rs -o $OUT/far && $OUT/far 3 2>&1 | grep bounds'
say 'cancho stops too'
run 'cancho build far.cho --std --backend native -o $OUT/far && $OUT/far 1'
refused '$OUT/far 3'
