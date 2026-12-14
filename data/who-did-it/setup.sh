#!/bin/sh
# Builds cancho-db with cancho, and starts it (and PostgreSQL beside it) with the shop demo.sh uses.
#   sh setup.sh build           clones cancho-db and what it is built from, at fixed commits, into $SRC (under a minute after the clones)
#   sh setup.sh start <dir>     both databases running in <dir>, with the same products and customers
#   sh setup.sh agent <dir>     the agent's side: the sidecar that holds its key, from <dir>/agent.pw
#   sh setup.sh stop <dir>
# Needs cancho 0.1.2, git, Docker, psql and Python 3 (with its venv: the log's verifier uses the cryptography package).
set -eu
HERE=$(cd "$(dirname "$0")" && pwd); SRC=${SRC:-${TMPDIR:-/tmp}/cancho-db-video}; REV=${REV:-a9093a7ca1e2c4305608951296018e944e64d18d}
get() {
  [ -d "$SRC/$1" ] || git clone -q "https://github.com/alpibrusl/$1" "$SRC/$1"
  git -C "$SRC/$1" checkout -q "$2" 2> /dev/null || { git -C "$SRC/$1" fetch -q origin "$2"; git -C "$SRC/$1" checkout -q "$2"; }
}
waits() { i=0; until "$@" > /dev/null 2>&1; do i=$((i + 1)); [ $i -lt 120 ] || { echo "setup: no answer: $*" >&2; exit 1; }; sleep 0.5; done; }
SHOP="create table products (sku text primary key, name text not null, cents integer not null);
create table customers (id integer primary key, email text not null);
insert into products values ('COF-01','Espresso',1490),('TEA-01','Green tea',890),('TEA-03','Oolong',1890);
insert into customers values (1,'one@shop.test')"
case $1 in
build)
  mkdir -p "$SRC/bin"
  if [ ! -f "$SRC/done-$REV" ]; then
    get cancho-db $REV; get cancho 431f76288e9bbcfa361f608e1355b55b2de25523; get cancho-token 9fab9c0f444791785f0612549bb5c73ac23e9874
    # the first Python here that can make an environment
    for py in python3 python3.14 python3.13 python3.12; do rm -rf "$SRC/venv"; "$py" -m venv "$SRC/venv" > /dev/null 2>&1 && break; done
    "$SRC/venv/bin/pip" install -q --disable-pip-version-check cryptography
    cd "$SRC/cancho-db"; mkdir -p build
    # the build lines are cancho-db's own, from its scripts/check.sh
    { echo 'set -e; CANCHO=cancho; CANCHO_REPO=$SRC/cancho; TOKEN_REPO=$SRC/cancho-token'; grep -E '^(TLS_PKG=|TOKEN_PKG=|for f in .*TLS_PKG=)' scripts/check.sh
      for o in engine keys logexport sidecar; do grep -E "^\"\\\$CANCHO\" build .* -o build/$o\$" scripts/check.sh; done; } > build/video.sh
    SRC=$SRC sh build/video.sh
    for o in engine keys logexport sidecar; do cp build/$o "$SRC/bin/$o"; done
    printf '#!/bin/sh\nexec "%s" "%s" "$@"\n' "$SRC/venv/bin/python" "$SRC/cancho-db/tools/verify.py" > "$SRC/bin/verify.py"; chmod +x "$SRC/bin/verify.py"
    touch "$SRC/done-$REV"
  fi
  cancho build --std "$HERE/forge.cho" "$SRC/cancho-db/src/commit.cho" "$SRC/cancho-db/src/build.cho" -o "$SRC/bin/forge" ;;
start)
  cd "$2"
  cat > services <<S
[postgres-owner]
host=127.0.0.1
port=5471
user=postgres
password=owner
dbname=shop
[postgres-agent]
host=127.0.0.1
port=5471
user=pricing
password=agent
dbname=shop
[owner]
host=127.0.0.1
port=5472
user=owner
dbname=main
[agent]
host=127.0.0.1
port=5473
user=pricing
dbname=pricing
[agent-on-main]
host=127.0.0.1
port=5473
user=pricing
dbname=main
S
  # PostgreSQL 16: every change goes to its log, with the name of who made it
  docker run -d --name who-did-it --tmpfs /log:mode=0777 -p 127.0.0.1:5471:5432 -e POSTGRES_PASSWORD=owner -e POSTGRES_DB=shop postgres:16 \
    -c logging_collector=on -c log_directory=/log -c log_filename=postgres.log -c log_statement=mod -c 'log_line_prefix=%u: ' > /dev/null
  waits psql service=postgres-owner -c 'select 1'
  psql -q service=postgres-owner -c "$SHOP" > /dev/null
  # cancho-db: the root that signs tokens, the server's own signing key, and the owner's token
  keys root root.key root.pub; keys root server.key server.pub
  engine pages 5470 server.key root.pub > server.txt 2>&1 & echo $! > server.pid
  keys mint --key root.key --grants 'read:*,write:*,ddl:*,call:*' --database '*' --expires-in 3600 --out owner.pw 2> /dev/null
  waits grep -q listening server.txt
  sidecar 5472 127.0.0.1 5470 owner.pw > owner.txt 2>&1 & echo $! > owner.pid
  waits grep -q listening owner.txt
  echo "$SHOP" | tr -d '\n' | tr ';' '\n' | while read -r q || [ -n "$q" ]; do psql -q service=owner -c "$q" < /dev/null; done ;;
agent)
  cd "$2"; sidecar 5473 127.0.0.1 5470 agent.pw > agent.txt 2>&1 & echo $! > "$2/agent.pid"
  waits grep -q listening "$2/agent.txt" ;;
stop)
  cd "$2"; for p in agent owner server; do [ ! -f $p.pid ] || kill "$(cat $p.pid)" 2> /dev/null || true; done
  [ ! -f box ] || docker rm -fv who-did-it > /dev/null 2>&1 || true ;;
esac
