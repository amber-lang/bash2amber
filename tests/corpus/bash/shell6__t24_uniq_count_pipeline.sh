#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'red\nblue\nred\ngreen\nred\nblue\n' > colors.txt
top=$(sort colors.txt | uniq -c | sort -rn | head -n 2)
echo "$top"
first=$(echo "$top" | head -n 1 | awk '{ print $2 }')
echo "first=$first"
if [ "$(sort -u colors.txt | wc -l)" -eq 3 ]; then echo "three colors"; fi
cd /; rm -rf "$d"
