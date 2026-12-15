#!/bin/bash
f=$(mktemp); printf 'a b\nc d e\n\nf\n' > "$f"
n=0
while read -r -a words; do
  n=$((n+1))
  if [ ${#words[@]} -eq 0 ]; then continue; fi
  for w in "${words[@]}"; do
    if [[ $w == d ]]; then echo "found d on $n"; break 2; fi
  done
done < "$f"
rm -f "$f"
echo "n=$n"
