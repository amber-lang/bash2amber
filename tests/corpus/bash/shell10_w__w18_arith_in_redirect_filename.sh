#!/bin/bash
d=$(mktemp -d)
i=2
echo "shard $i" > "$d/part-$((i * 10)).txt"
ls "$d" | sed 's/[0-9]/N/g'
cat "$d/part-20.txt"
