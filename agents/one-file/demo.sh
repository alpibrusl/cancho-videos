#!/bin/sh
# Twenty agents edit one file: the usual way, then with a tool that asks which file they read. Every command of the video. Run it yourself: sh demo.sh
# No model runs here: a script does what each agent would do.
# Needs cancho 0.1.2 and git.
cd "$(dirname "$0")"; . ../../kit/demo.sh
SRC=${SRC:-${TMPDIR:-/tmp}/cancho-tools-video-97d71a1}; export SRC
sh setup.sh > "$OUT/build.txt" 2>&1 || { tail -n 20 "$OUT/build.txt"; echo "demo: cancho-tools did not build" >&2; exit 1; }
PATH=$SRC/bin:$PATH; export PATH
cp usual.sh careful.sh "$OUT"; cd "$OUT"
printf '%s\n' '01 Ada' '02 Bo' '03 Cleo' '04 Dan' '05 Eve' '06 Finn' '07 Gus' '08 Hana' '09 Ivo' '10 Jun' '11 Kai' '12 Lola' '13 Max' '14 Nia' '15 Otto' '16 Pia' '17 Quin' '18 Rosa' '19 Sam' '20 Tess' > people.txt
sed 's/ .*/ free/' people.txt > empty.txt; cp empty.txt sheet.txt
versions 'cancho --version'

say 'The village fair needs 20 people, one for each shift. The sign-up sheet'
run 'paste -d "\t" - - - - < sheet.txt'
say 'Each of them has an AI agent. This is what an agent does'
run 'cat usual.sh'
say 'All twenty start at the same time'
run 'while read shift name; do sh usual.sh $shift $name & done < people.txt > done.txt; wait'
run 'grep -c done done.txt'
say 'Twenty agents say: done. The sheet'
run 'paste -d "\t" - - - - < sheet.txt'
say 'One name. Each agent wrote back the whole sheet as it was when it read it,'
say 'without the names that came in since. And nobody was told'

echo
say 'AGAIN, with write, one of cancho-tools: say what you read, or no writing'
run 'cp empty.txt sheet.txt'
run 'cat careful.sh'
say 'A hash is the fingerprint of a file: another sheet, another hash'
run 'while read shift name; do sh careful.sh $shift $name & done < people.txt > done.txt; wait'
run 'paste -d "\t" - - - - < sheet.txt'
say 'Twenty names. Who had to read again?'
run 'ls refused.* | wc -l | tr -d " "'
say 'All but the first. What the agent of Gus was told'
run 'jsonq --root . --format text -p /error/message refused.07'
run 'jsonq --root . --format text -p /error/hint refused.07'

echo
say 'One more agent. It read the sheet this morning, and it wants shift 07 for Uma'
run 'env hash --root . --format text empty.txt | cut -c 1-64 > morning.txt'
run 'sed "s/^07 free/07 Uma/" empty.txt > uma.txt'
refused 'write --root . --if-sha256 $(cat morning.txt) --stdin sheet.txt < uma.txt > answer.txt'
run 'jsonq --root . --format text -p /error/rule answer.txt'
say 'The usual way, that would be the end of twenty names. Now it looks again'
run 'grep ^07 sheet.txt'
say 'Taken. It can ask Uma for another day, and Gus keeps his shift'
echo
