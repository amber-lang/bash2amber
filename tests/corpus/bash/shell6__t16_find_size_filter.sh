#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
head -c 5 /dev/zero | tr '\0' x > small.dat
head -c 50 /dev/zero | tr '\0' x > big.dat
mkdir nested
head -c 20 /dev/zero | tr '\0' y > nested/mid.dat
find . -type f -size +10c | sort
find . -type f -size -10c -name '*.dat' | sort
find . -type f -name '*.dat' -exec wc -c {} + | sort -k2 | head -n 3
cd /; rm -rf "$d"
