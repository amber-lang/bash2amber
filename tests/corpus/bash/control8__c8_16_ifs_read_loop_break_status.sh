#!/bin/bash
data=$'a:1\nb:2\n#c:3\nd:4\n'
seen=0
while IFS=: read -r key val; do
  [[ $key == \#* ]] && continue
  seen=$((seen+1))
  if [[ $val -ge 4 ]]; then
    echo "stop at $key"
    break
  fi
  echo "$key=$val"
done <<< "$data"
echo "seen=$seen"
