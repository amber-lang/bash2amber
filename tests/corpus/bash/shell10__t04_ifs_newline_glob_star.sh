#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
touch 'a*b' ab
IFS=$'\n'
files=$(printf '%s\n' 'x y' 'z')
set -f
for f in $files; do echo "<$f>"; done
set +f
unset IFS
echo "${files//$'\n'/|}"
