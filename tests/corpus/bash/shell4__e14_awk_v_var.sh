#!/bin/bash
sep=":"
min=2
printf 'a:1\nb:5\nc:3\nd:0\n' > kv.txt
awk -v sep="$sep" -v min="$min" -F"$sep" '$2 >= min { print $1 sep $2 }' kv.txt
awk -v label=total '{ s += $2 } END { print label, s }' FS=: kv.txt
