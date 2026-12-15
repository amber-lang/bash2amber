#!/bin/bash
n=0
if [ $((n++)) -eq 0 ]; then echo "was zero"; fi
echo "n=$n"
[ $((n += 2)) -eq 3 ] && echo "three n=$n"
