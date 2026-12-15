#!/bin/bash
touch empty.txt
printf 'x' > full.txt
mkdir sub
for f in empty.txt full.txt sub missing.txt; do
  [ -e "$f" ] || { echo "$f: missing"; continue; }
  [ -f "$f" ] && echo "$f: regular"
  [ -d "$f" ] && echo "$f: directory"
  [ -s "$f" ] && echo "$f: has size"
  [ -z "$(cat "$f" 2>/dev/null)" ] && echo "$f: empty content"
done
[ full.txt -nt empty.txt ] && echo "full newer" || echo "not newer"
