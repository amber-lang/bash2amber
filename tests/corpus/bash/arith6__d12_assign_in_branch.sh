#!/bin/bash
mode=${1:-fast}
if [[ $mode == fast ]]; then
    base=10
    mult=3
fi
echo "base+1=$(( base + 1 ))"
echo "mult*2=$(( mult * 2 ))"
for k in 1 2; do
    if (( k == 2 )); then
        last=$(( k * 100 ))
    fi
done
echo "last=$(( last + 1 ))"
