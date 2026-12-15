#!/bin/bash
set -e
count=0
for f in a b; do
    ((count++))
done
echo "count=$count"
