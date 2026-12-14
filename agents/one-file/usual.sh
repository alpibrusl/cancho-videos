# usual.sh SHIFT NAME: an agent puts NAME on the sheet
cp sheet.txt read.$1                              # it reads the sheet
sleep "$((1 + ${1%?})).${1#?}"                    # it thinks, 1 to 3 seconds
sed "s/^$1 free/$1 $2/" read.$1 > new.$1          # it makes its change
cp new.$1 sheet.txt && echo "$2: done"            # it writes the sheet back
