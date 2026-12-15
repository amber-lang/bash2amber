#!/bin/bash
n=0
(( n += 5 )) && echo "n now $n"
(( n > 10 )) && echo "huge" || (( n -= 1 )) && echo "n=$n"
m=$(( n * 2 )) && echo "m=$m"
