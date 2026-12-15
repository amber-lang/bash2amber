#!/bin/bash
cat > conf.txt <<CONF
# comment
user:alice:/home/alice:bash
user:bob:/home/bob:zsh
CONF
while IFS=: read -r kind name home shell; do
  [[ $kind == \#* ]] && continue
  echo "$name lives in $home using ${shell:-sh}"
done < conf.txt
