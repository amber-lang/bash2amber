#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
exec {out}>log.txt
echo "via named fd" >&$out
exec {out}>&-
cat log.txt
cd /; rm -rf "$d"
