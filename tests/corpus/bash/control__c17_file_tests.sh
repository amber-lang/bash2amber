#!/bin/bash
t=$(mktemp -d)
f="$t/file.txt"; d="$t/sub"
echo data > "$f"; mkdir "$d"
[ -f "$f" ] && echo "regular"
[ -d "$d" ] && echo "dir"
[ -e "$t/none" ] || echo "no such"
[[ -e $f && -s $f ]] && echo "exists and nonempty"
[ -d "$f" ] || echo "file is not dir"
rm -rf "$t"
