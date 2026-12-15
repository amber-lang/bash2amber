#!/bin/bash
sep=":"
data="root:x:0:0
user:x:1000:1000
nobody:x:65534:65534"
echo "$data" | awk -F "$sep" -v min=1000 '$3 >= min { printf "%-8s %s\n", $1, $3 }'
