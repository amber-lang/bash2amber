#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
target="result.log"
cmd="printf 'evaluated\n' > $target"
eval "$cmd"
cat "$target"
name=greeting; val=hi
eval "$name=\$val-there"
echo "$greeting"
eval "echo \${$name}"
cd /; rm -rf "$d"
