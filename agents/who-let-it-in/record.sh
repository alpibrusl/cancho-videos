# record.sh: when the agent says "finished", the program that runs it does this
cancho vcs record --all --author 'agent <agent@shop.example>' \
    --grant src/price.cho \
    --intent-prompt 'ten per cent off everything'
