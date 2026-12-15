#!/bin/bash
has_more() { (( $1 > 0 )); }
n=3
while has_more "$n"; do
    echo "n=$n"
    n=$(( n - 1 ))
done
echo "done n=$n"
