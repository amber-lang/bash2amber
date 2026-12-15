#!/bin/bash
count=0
out=$(for i in 1 2 3; do count=$((count+1)); echo x; done)
echo "count=$count"
echo "$out" | wc -l
(( count += 10 ))
echo "count=$count"
