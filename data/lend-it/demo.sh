#!/bin/sh
# Agents that lend each other access for 30 seconds, on PostgreSQL and on cancho-db. Every command of the video. Run it yourself: sh demo.sh
# No model runs here: we type what each agent would do.
# Needs cancho 0.1.2, git, Docker, psql and Python 3. Uses ports 5470 and 5471 on this computer.
cd "$(dirname "$0")"; SETUP=$PWD/setup.sh; . ../../kit/demo.sh
export REV=dc07aa79c3b93287c415358257aacf65046ee3d4
SRC=${SRC:-${TMPDIR:-/tmp}/cancho-db-video-$(echo $REV | cut -c1-7)}; export SRC
sh ../who-did-it/setup.sh build > "$OUT/build.txt" 2>&1 || { tail -n 20 "$OUT/build.txt"; echo "demo: cancho-db did not build" >&2; exit 1; }
PATH=$SRC/bin:$PATH; export PATH
cancho build --std who.cho "$SRC/cancho-db/src/commit.cho" "$SRC/cancho-db/src/build.cho" -o "$SRC/bin/who"
! docker inspect lend-it > /dev/null 2>&1 || { echo "demo: there is already a container named lend-it" >&2; exit 1; }
docker image inspect postgres:16 > /dev/null 2>&1 || docker pull -q postgres:16 > /dev/null
cd "$OUT"; touch box; trap 'sh "$SETUP" stop "$OUT"; rm -rf "$OUT"' EXIT
export PGSERVICEFILE=$OUT/services PSQLRC=/dev/null PAGER=cat
sh "$SETUP" start "$OUT" || { echo "demo: the databases did not start" >&2; exit 1; }
cat > lend.sql <<'T'
select now() + interval '30 seconds' as ends \gset
create role scout login password 'scout' valid until :'ends';
grant select on products to scout;
T
cat > work.sql <<'T'
select * from products order by sku;
\! sleep 40
select * from products order by sku;
T
# the loan's end, a second late; and the moment an agent's connection has had its n answers
lent() { END=$(($(date +%s) + 31)); }
ended() { while [ "$(date +%s)" -le "$END" ]; do sleep 0.2; done; }
answers() { until [ "$(grep -cE '^\(|FATAL' "$2")" -ge "$1" ]; do sleep 0.2; done; sleep 0.5; }
versions 'cancho --version' 'docker exec lend-it postgres --version' 'psql --version'

say 'Night, in a shop. The owner sleeps, a manager agent works. Tomorrow is a sale'
say 'It lends a scout, the agent of another company, the prices for 30 seconds'
say 'What the scout will do: read the prices, stay connected, and read them again'
run 'cat work.sql'
echo
say 'FIRST, PostgreSQL 16. The manager makes a role that ends in 30 seconds'
run 'cat lend.sql'
lent
run 'psql service=postgres-manager -f lend.sql'
run 'psql service=postgres-scout -f work.sql > scout.txt 2>&1 &'
answers 1 scout.txt
refused 'psql service=postgres-scout -c "select * from stock"'
say 'The scout can read the prices, and nothing else. Its 30 seconds run'
ended
say 'Time is up. The manager writes the sale price, a secret until tomorrow'
run 'psql service=postgres-manager -c "update products set cents = 990 where sku = '"'COF-01'"'"'
say 'The scout cannot come in again'
refused 'psql service=postgres-scout -c "select * from products"'
say 'But the scout never left. What its open connection got'
answers 2 scout.txt
run 'cat scout.txt'
say '990. The door was locked, with the scout inside. Somebody has to throw it out'

echo
say 'THEN, cancho-db: a database of its own. We switch PostgreSQL off'
run 'docker stop -t 2 lend-it'
say 'The owner gave the manager the shop, for an hour'
run 'keys mint --key root.key --grants "read:*,write:*" --expires-in 3600 --out manager.pw 2> manager.id'
say 'The manager lends pieces of it. It asks nobody: not the owner, not the server'
say 'To the scout, the prices, for 30 seconds'
lent
run 'keys mint --from manager.pw --grants "read:products,read:products.*" --expires-in 30 --out scout.pw 2> scout.id'
say 'The scout has a helper, and lends it everything, for a year'
run 'keys mint --from scout.pw --grants "read:*,write:*" --expires-in 31536000 --out helper.pw 2> helper.id'
run 'PGPASSWORD=$(cat scout.pw) psql service=shop -f work.sql > scout.txt 2>&1 &'
run 'PGPASSWORD=$(cat helper.pw) psql service=shop -f work.sql > helper.txt 2>&1 &'
answers 1 scout.txt; answers 1 helper.txt
say 'The helper tries the everything it was promised'
refused 'PGPASSWORD=$(cat helper.pw) psql service=shop -c "update products set cents = 1" -c "select * from customers"'
say 'Meanwhile, to a packer, the stock, for ten minutes'
run 'keys mint --from manager.pw --grants "read:stock,read:stock.*,write:stock" --expires-in 600 --out packer.pw 2> packer.id'
run 'PGPASSWORD=$(cat packer.pw) psql service=shop -c "update stock set units = 11 where sku = '"'COF-01'"'"'
refused 'PGPASSWORD=$(cat packer.pw) psql service=shop -c "select * from customers"'
ended
say 'The 30 seconds are over. The manager writes the price of the sale'
run 'PGPASSWORD=$(cat manager.pw) psql service=shop -c "update products set cents = 990 where sku = '"'COF-01'"'"'
say 'The helper tries to come in again. It was lent a year'
refused 'PGPASSWORD=$(cat helper.pw) psql service=shop -c "select * from products"'
say 'You cannot lend what you do not have. And the open connection of the scout?'
answers 2 scout.txt; answers 2 helper.txt
run 'cat scout.txt'
say 'It asked again, and was cut off. Its helper too'
run 'grep -E "COF|FATAL" helper.txt'
say 'We stop the server, and read its log without it. Who changed what?'
run 'kill $(cat server.pid)'
run 'for f in log tokens stmts; do logexport pages $f > $f; done'
run 'who log manager.id packer.id scout.id helper.id | tail -n 2'
say 'Is the log to be believed? Anybody can check it'
run 'verify.py log --root $(cat root.pub) --tokens tokens --stmts stmts'
say 'Each change was allowed by the token it names, and made before it ended'
echo
