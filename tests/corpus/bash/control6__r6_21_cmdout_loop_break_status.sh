#!/bin/bash
seen=""
while read -r word; do
  seen+="$word "
  [ "$word" = stop ] && break
done < <(printf 'go\nrun\nstop\nnever\n')
echo "seen: $seen"
echo "rc=$?"
