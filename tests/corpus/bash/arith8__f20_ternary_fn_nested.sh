#!/bin/bash
pick() { echo $(( $1 > $2 ? $1 : $2 )); }
m=$(pick 4 9)
n=$(pick $m 6)
echo "m=$m n=$n"
echo $(( n > 5 ? (n - 5) * 2 : -1 ))
