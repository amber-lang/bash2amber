#!/bin/bash
tmp=$(mktemp)
echo "scratch data" > "$tmp"
if [ -s "$tmp" ]; then echo "non-empty"; fi
cat "$tmp"
rm -f "$tmp"
if [ -e "$tmp" ]; then echo "still there"; else echo "removed"; fi
