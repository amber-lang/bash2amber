#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
echo "alpha" > present.txt
grep -q alpha present.txt && echo "found alpha" || echo "no alpha"
grep -q omega present.txt && echo "found omega" || echo "no omega"
cp nosuch.txt copy.txt 2>/dev/null && echo "copied" || echo "copy failed"
mkdir sub && cd sub && echo "in sub" || echo "mkdir failed"
pwd | grep -c sub
cd /; rm -rf "$d"
