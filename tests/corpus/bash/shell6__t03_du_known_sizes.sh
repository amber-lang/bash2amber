#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
mkdir data
head -c 1000 /dev/zero > data/a.bin
head -c 2500 /dev/zero > data/b.bin
head -c 500 /dev/zero > data/c.bin
size=$(du -sb data | cut -f1)
echo "bytes=$size"
if [ "$size" -ge 4000 ]; then echo "big dir"; fi
du -sb data/* | sort -n | awk '{ print $2, $1 }'
rm -rf "$d"
