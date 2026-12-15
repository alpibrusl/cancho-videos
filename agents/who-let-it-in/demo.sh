#!/bin/sh
# An agent changes a shop's program: what it may touch, who lets it in, and who asked for each line. Every command of the video. Run it yourself: sh demo.sh
# No model runs here: we type what the agent would do.
# Needs cancho 0.1.2 and jq.
cd "$(dirname "$0")"; . ../../kit/demo.sh
mkdir -p "$OUT/shop/src" "$OUT/agent"; cp price.cho refund.cho "$OUT/shop/src"; cp record.sh "$OUT"; cd "$OUT/shop"
versions 'cancho --version'

say 'A shop. Its program has two files: the price, and the refunds'
run 'cat src/price.cho src/refund.cho'
say 'The owner keeps it in cancho vcs, and makes a key'
run 'cancho vcs init | jq .ok'
run 'cancho vcs record --all --author "owner <owner@shop.example>" --intent-prompt "the shop" | jq .ok'
run 'cancho vcs keys new owner > key.json; mv key.json ..'
say 'One rule: main, the program the shop runs, moves only with a yes signed with that key'
run 'cancho vcs proposal require main --approver $(jq -r .key ../key.json) | jq .ok'

echo
say 'The agent works in a folder of its own, on a copy'
cd ../agent
run 'cancho vcs init | jq .ok'
run 'cancho vcs pull ../shop main | jq .ok; cancho vcs restore . | jq .ok'
say 'The owner asks: ten per cent off everything. The agent does it, and a bit more'
run 'sed "s/cents;/cents - cents \/ 10;/" ../shop/src/price.cho > src/price.cho'
run 'sed "s/30/90/" ../shop/src/refund.cho > src/refund.cho'
run 'diff -r ../shop/src src | grep "^[<>]"'
say 'Refunds for 90 days. Nobody asked for that. It says: finished'
run 'cat ../record.sh'
say 'The grant: the price, and no other file'
refused 'sh ../record.sh > ../said.json'
run 'jq -r ".refused | .tag, .path" ../said.json'
run 'cancho vcs restore src/refund.cho | jq -c .restored'
run 'sh ../record.sh > ../said.json; jq -c .touched ../said.json'
say 'Now only the price. Can the agent put it in the shop itself?'
refused 'cancho vcs push ../shop main > ../said.json'
run 'jq -r .refused.tag ../said.json'
say 'In its own folder, yes. In the shop, no. It can ask: a branch, and a proposal'
run 'cancho vcs branch create sale | jq .ok; cancho vcs push ../shop sale | jq .ok'
cd ../shop
run 'cancho vcs proposal open --target main --head sale | jq -r .id > ../id'
say 'The agent has a key too, and signs a yes of its own'
run 'cancho vcs keys new agent | jq .ok'
run 'cancho vcs proposal decide $(cat ../id) --decision accepted --key agent | jq .ok'
refused 'cancho vcs proposal merge $(cat ../id) > ../said.json'
run 'jq -r .refused.tag ../said.json'

echo
say 'The owner reads what would change, and signs'
run 'cancho vcs diff main sale | jq -j ".files[].hunks[].lines[] | select(.op != \" \") | .op + .text"'
run 'cancho vcs proposal decide $(cat ../id) --decision accepted --key owner | jq .ok'
run 'cancho vcs proposal merge $(cat ../id) | jq .ok'
run 'cancho vcs restore src/price.cho | jq .ok; cat src/price.cho'

echo
say 'Months later, somebody reads line 4. Who wrote this, and why?'
run 'cancho vcs blame src/price.cho | jq -r ".lines[3] | .text, .author, .intent.prompt"'
say 'And who let it in?'
run 'cancho vcs proposal show $(cat ../id) | jq -r ".state, .decisions[0].key" > ../yes; head -n 1 ../yes'
run 'cancho vcs keys list | jq -r ".trusted[] | .key + \" \" + .name" | grep -F "$(tail -n 1 ../yes)" | cut -d " " -f 2'
say 'Has anybody changed a record since? All of them are checked again, with the signatures'
run 'cancho vcs verify | jq .sound'
echo
