#!/bin/bash
count=0
for f in a b c; do (( count++ )); done
echo "count=$count"
exit $(( count * 2 + 1 ))
