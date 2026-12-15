#!/bin/bash
data=$(printf '%s\n' 5 3 9 1 7 2)
echo "$data" | sort -n | head -n 3 | awk '{ sum += $1 } END { print "sum=" sum }'
