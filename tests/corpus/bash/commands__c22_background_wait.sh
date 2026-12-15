#!/bin/bash
d=$(mktemp -d)
(sleep 0; echo job1 > "$d/1.txt") &
(sleep 0; echo job2 > "$d/2.txt") &
wait
cat "$d/1.txt" "$d/2.txt"
rm -rf "$d"
echo "all done"
