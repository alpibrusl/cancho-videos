#!/bin/sh
# Builds three of cancho-tools with cancho: hash, write and jsonq, into $SRC/bin. At a fixed commit, in under a minute. Needs cancho 0.1.2 and git.
set -eu
REV=6d0f632
[ ! -f "$SRC/done" ] || exit 0
rm -rf "$SRC"; mkdir -p "$SRC/bin"
git clone -q https://github.com/alpibrusl/cancho-tools "$SRC/cancho-tools"
cd "$SRC/cancho-tools"; git checkout -q $REV
for tool in hash write jsonq; do cancho build --bin $tool; cp build/$tool "$SRC/bin/$tool"; done
touch "$SRC/done"
