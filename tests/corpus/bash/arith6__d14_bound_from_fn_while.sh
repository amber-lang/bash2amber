#!/bin/bash
depth() { echo $(( $1 / 3 )); }
i=0
while (( i < $(depth 30) )); do
    echo "i=$i"
    (( i++ ))
done
n=$(depth 100)
until (( n <= 0 )); do
    n=$(( n - 10 ))
done
echo "n=$n i=$i"
