#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
: > empty.txt
printf 'one\ntwo\n' > two.txt
for f in empty.txt two.txt; do
  if [ "$(wc -l < "$f")" -eq 0 ]; then
    echo "$f: empty"
  elif [ "$(wc -l < "$f")" -gt 1 ]; then
    echo "$f: many"
  fi
done
cnt=$(grep -c . two.txt empty.txt 2>/dev/null | tail -n 1)
echo "cnt=$cnt"
cd /; rm -rf "$d"
