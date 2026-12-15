#!/bin/sh
# Starts cancho-db, and PostgreSQL beside it, with the shop demo.sh uses. (Building cancho-db is ../who-did-it/setup.sh's work.)
#   sh setup.sh start <dir>     both databases running in <dir>, with the same products, stock and customers
#   sh setup.sh stop <dir>
set -eu
waits() { i=0; until "$@" > /dev/null 2>&1; do i=$((i + 1)); [ $i -lt 120 ] || { echo "setup: no answer: $*" >&2; exit 1; }; sleep 0.5; done; }
SHOP="create table products (sku text primary key, cents integer not null);
create table stock (sku text primary key, units integer not null);
create table customers (id integer primary key, email text not null);
insert into products values ('COF-01',1490),('TEA-01',890);
insert into stock values ('COF-01',12),('TEA-01',30);
insert into customers values (1,'one@shop.test')"
cd "$2"
case $1 in
start)
  for who in owner:postgres manager:manager scout:scout; do
    printf '[postgres-%s]\nhost=127.0.0.1\nport=5471\nuser=%s\npassword=%s\ndbname=shop\n' "${who%:*}" "${who#*:}" "${who%:*}"
  done > services
  printf '[shop]\nhost=127.0.0.1\nport=5470\nuser=agent\ndbname=main\n' >> services
  # PostgreSQL 16: the manager may make roles, and hand on what it has on products and stock
  docker run -d --name lend-it -p 127.0.0.1:5471:5432 -e POSTGRES_PASSWORD=owner -e POSTGRES_DB=shop postgres:16 > /dev/null
  waits psql service=postgres-owner -c 'select 1'
  psql -q service=postgres-owner -c "$SHOP" -c "create role manager login createrole password 'manager'" -c 'grant select, update on products, stock to manager with grant option' > /dev/null
  # cancho-db: the root that signs tokens, the server's own signing key, and the owner's token
  keys root root.key root.pub; keys root server.key server.pub
  engine pages 5470 server.key root.pub > server.txt 2>&1 & echo $! > server.pid
  keys mint --key root.key --grants 'read:*,write:*,ddl:*' --expires-in 3600 --out owner.pw 2> /dev/null
  waits grep -q listening server.txt
  echo "$SHOP" | tr -d '\n' | tr ';' '\n' | while read -r q || [ -n "$q" ]; do PGPASSWORD=$(cat owner.pw) psql -q service=shop -c "$q" < /dev/null; done ;;
stop)
  [ ! -f server.pid ] || kill "$(cat server.pid)" 2> /dev/null || true
  [ ! -f box ] || docker rm -fv lend-it > /dev/null 2>&1 || true ;;
esac
