#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'a\nb\n' > in.txt
cmd="sort -r"
flags="-n"
$cmd in.txt
$cmd $flags in.txt
cd /; rm -rf "$d"
