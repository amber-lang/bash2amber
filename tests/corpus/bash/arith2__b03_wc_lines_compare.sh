#!/bin/bash
f=$(mktemp)
printf '%s\n' alpha beta gamma delta > "$f"
n=$(wc -l < "$f")
if [ "$n" -gt 3 ]; then
  echo "more than 3: $n"
fi
if (( n == 4 )); then echo "four"; fi
count=$(wc -l < "$f" | tr -d ' ')
echo $((count * 2))
rm -f "$f"
