#!/bin/bash
a=([0]=x [5]=y [9]=z)
echo "len ${#a[@]}"
for i in "${!a[@]}"; do echo "$i=${a[$i]}"; done
echo "idx ${!a[*]}"
