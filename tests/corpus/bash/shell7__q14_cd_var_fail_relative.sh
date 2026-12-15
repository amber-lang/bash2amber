#!/bin/bash
d=$(mktemp -d)
mkdir "$d/real"
touch "$d/real/marker"
dest="$d/real/nothere"
if cd "$dest" 2>/dev/null; then
  echo "entered"
else
  echo "cd failed"
fi
cd "$d/real" && ls
rm -rf "$d"
