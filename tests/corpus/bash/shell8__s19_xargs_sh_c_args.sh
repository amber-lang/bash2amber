#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'a b\nc\n' | xargs -n1 sh -c 'printf "<%s>\n" "$0"'
printf '1 2 3 4\n' | xargs -n 2 echo pair:
printf 'x\n' | xargs -t echo 2>/dev/null
cd /; rm -rf "$d"
