#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'alpha\nbeta gamma\n' > list.txt
xargs -I{} echo "item: {}" < list.txt
xargs -I{} sh -c 'echo "len=${#1}" ' _ {} < list.txt
cat list.txt | xargs -I [] printf '[%s]\n' []
cd /; rm -rf "$d"
