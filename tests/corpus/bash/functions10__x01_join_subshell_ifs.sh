#!/bin/bash
join() { (IFS=,; echo "$*"); }
out=$(join a b "c d" e)
echo "$out"
echo "$(join x)"
