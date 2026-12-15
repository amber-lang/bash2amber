#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
target=combined.txt
{ echo out; echo err >&2; } > "$target" 2>&1
sort "$target"
cd /; rm -rf "$d"
