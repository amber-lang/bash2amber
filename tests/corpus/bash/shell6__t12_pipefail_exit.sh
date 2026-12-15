#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'a\n' > f.txt
set -o pipefail
grep zzz f.txt | wc -l
echo "rc1=$?"
cat f.txt | head -n 1
echo "rc2=$?"
false | true
echo "rc3=$?"
set +o pipefail
false | true
echo "rc4=$?"
rm -rf "$d"
