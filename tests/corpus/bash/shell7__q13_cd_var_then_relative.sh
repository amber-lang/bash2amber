#!/bin/bash
base=$(mktemp -d)
mkdir -p "$base/a b/c"
echo hi > "$base/a b/c/note.txt"
target="$base/a b"
cd "$target" || exit 1
cd c
pwd | sed "s|$base|BASE|"
cat note.txt
cd ../.. && pwd | sed "s|$base|BASE|"
rm -rf "$base"
