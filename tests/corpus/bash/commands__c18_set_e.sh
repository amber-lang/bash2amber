#!/bin/bash
set -e
d=$(mktemp -d)
cd "$d"
echo one > f.txt
cp f.txt g.txt
mv g.txt h.txt
ls h.txt
rm h.txt f.txt
cd /
rmdir "$d"
echo "end"
false
echo "never printed"
