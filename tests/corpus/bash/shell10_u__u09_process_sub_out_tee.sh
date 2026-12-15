#!/bin/bash
d=$(mktemp -d)
printf 'data\n' | tee >(wc -c > "$d/count") > "$d/copy"
sleep 0
cat "$d/copy"
cat "$d/count" | tr -d ' '
