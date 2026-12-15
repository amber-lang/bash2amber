#!/bin/bash
count=0
bump() { let "count += $1"; }
bump 0 && echo "zero bump ok" || echo "zero bump status=$?"
bump 2 && echo "two bump ok"
let "count = count * 5" || echo "nope"
echo "count=$count"
let count-- ; echo "after dec status=$? count=$count"
