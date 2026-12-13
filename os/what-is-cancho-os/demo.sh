#!/bin/sh
# What is cancho-os? Every command of the video. Run it yourself: sh demo.sh
# An agent that should only see one folder: as a program of yours, in a container, and on cancho-os (in QEMU, no board needed).
# Needs cancho 0.1.2, git, Docker, QEMU (qemu-system-aarch64), mtools and ssh. setup.sh builds and starts the system.
cd "$(dirname "$0")"; HERE=$PWD; . ../../kit/demo.sh
sh setup.sh build > "$OUT/build.txt" 2>&1 || { tail -n 20 "$OUT/build.txt"; echo "demo: cancho-os did not build" >&2; exit 1; }
OS=${SRC:-${TMPDIR:-/tmp}/cancho-os-video}/cancho-os; export OS
docker image inspect alpine:3.22 > /dev/null 2>&1 || docker pull -q alpine:3.22 > /dev/null
cd "$OUT"; mkdir WORK PRIVATE; echo 'Buy milk' > WORK/LIST.TXT; echo 'PIN 4321' > PRIVATE/PIN.TXT
trap 'kill "$(cat "$OUT/pid" 2>/dev/null)" 2>/dev/null; rm -rf "$OUT"' EXIT
sh "$HERE/setup.sh" start "$OUT"
versions 'cancho --version' 'docker --version' 'qemu-system-aarch64 --version | head -n 1'

say 'Two folders. The agent needs WORK. It has no business in PRIVATE'
run 'grep . WORK/* PRIVATE/*'
say 'On your computer, what you start can read what you can read'
run 'sh -c "cat PRIVATE/PIN.TXT"'
say 'A container can be given one folder. Then the other is not there'
refused 'docker run --rm -v "$PWD/WORK:/WORK" alpine:3.22 cat /PRIVATE/PIN.TXT'

say 'cancho-os is another system: no Linux and no C under it. The compiler says so'
run 'sed -n "/^never/p; /foreign/p" $OS/build/authority.txt'
say 'It is running. Each key is lent something. The agent has one folder'
run 'ssh -F ssh.conf owner about'
run 'ssh -F ssh.conf owner "cat KEYS.TXT" | sed "s/AAAA[^ ]*/.../"'
say 'The agent comes in with its key'
run 'ssh -F ssh.conf agent "cat WORK/LIST.TXT"'
refused 'ssh -F ssh.conf agent "cat PRIVATE/PIN.TXT"'
say 'Inside its folder it can still make a mistake'
run 'ssh -F ssh.conf agent "replace WORK/LIST.TXT --old milk --new beer --format text"'
say 'The system wrote down both: what it was refused, and what it changed'
run 'ssh -F ssh.conf owner "cat LOG.TXT" | awk "\$5 == \"agent\" { print \"run \" \$2, \$5, \$6, \$7 }"'
say 'Put that run back'
run 'ssh -F ssh.conf owner "undo run 3"'
run 'ssh -F ssh.conf owner "cat WORK/LIST.TXT"'
say 'And lend it less: only to read. Nothing has to start again'
run 'ssh -F ssh.conf owner "replace KEYS.TXT --old write:WORK --new read:WORK --format text"'
refused 'ssh -F ssh.conf agent "replace WORK/LIST.TXT --old milk --new beer --format text"'
run 'ssh -F ssh.conf agent "cat WORK/LIST.TXT"'
