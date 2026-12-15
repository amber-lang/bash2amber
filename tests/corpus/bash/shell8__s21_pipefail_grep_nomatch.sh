#!/bin/bash
set -o pipefail
printf 'a\nb\n' > f.txt
if printf '%s\n' "$(cat f.txt)" | grep -q zz; then echo found; else echo "not found rc=$?"; fi
cnt=$(cat f.txt | grep zz | wc -l)
echo "cnt=$cnt"
cat f.txt | grep zz | wc -l; echo "st=${PIPESTATUS[*]}"
rm -f f.txt
