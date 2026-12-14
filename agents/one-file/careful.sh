# careful.sh SHIFT NAME: the same agent, and it says which sheet it read
look() { cp sheet.txt read.$1; env hash --root . --format text read.$1 > hash.$1; }
look $1                                           # it reads the sheet
sleep "$((1 + ${1%?})).${1#?}"                    # it thinks, 1 to 3 seconds
until sed "s/^$1 free/$1 $2/" read.$1 > new.$1    # it makes its change
  write --root . --if-sha256 $(cut -c 1-64 hash.$1) --stdin sheet.txt < new.$1 > said.$1
do cp said.$1 refused.$1; look $1; done           # refused: it reads again
echo "$2: done"
