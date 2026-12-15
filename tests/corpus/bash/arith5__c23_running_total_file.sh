#!/bin/bash
f=$(mktemp -d)/data.txt
printf 'alpha 4\nbeta 9\ngamma -2\n' > "$f"
total=0
count=0
while read -r name val; do
    total=$(( total + val ))
    count=$(( count + 1 ))
    echo "$name: running=$total"
done < "$f"
echo "count=$count total=$total"
