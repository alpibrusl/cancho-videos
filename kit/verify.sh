#!/bin/sh
# Runs a demo again and compares everything it prints with expected.txt, the output the videos were made from.
#   kit/verify.sh                      every demo
#   kit/verify.sh language/hidden-read [--write]
set -eu
cd "$(dirname "$0")/.."
ok=0
for d in ${1:-$(ls -d */*/demo.sh | xargs -n 1 dirname)}; do
  # the temporary home of a demo that installs has another name every time, the installer's advice depends on the machine,
  # and Linux's shell adds a line of its own when a program is stopped (the exit code below it says the same)
  NO_VERSIONS=1 sh "$d/demo.sh" 2>&1 | sed -e 's#/[^ ]*/home/\.local#$HOME/.local#g' -e '/^ready: /d' -e '/^note: /d' -e '/^Illegal instruction/d' > "${TMPDIR:-/tmp}/said.$$" || true
  if grep '^demo: ' "${TMPDIR:-/tmp}/said.$$"; then echo "FAILED: $d"; tail -n 12 "${TMPDIR:-/tmp}/said.$$"; rm "${TMPDIR:-/tmp}/said.$$"; ok=1; continue; fi
  if [ "${2:-}" = --write ]; then cat "${TMPDIR:-/tmp}/said.$$" > "$d/expected.txt"; fi
  if diff "$d/expected.txt" "${TMPDIR:-/tmp}/said.$$"; then echo "same: $d"; else echo "DIFFERENT: $d"; ok=1; fi
  rm "${TMPDIR:-/tmp}/said.$$"
done
exit $ok
