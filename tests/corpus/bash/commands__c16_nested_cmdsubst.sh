#!/bin/bash
d=$(mktemp -d)
touch "$d/a.txt" "$d/b.log"
echo "count: $(ls "$d" | grep "$(echo txt)" | wc -l | tr -d ' ')"
echo "outer: $(echo "inner: $(echo deep)")"
rm -rf "$d"
