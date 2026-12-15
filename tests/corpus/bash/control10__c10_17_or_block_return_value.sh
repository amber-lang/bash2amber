#!/bin/bash
get() { case $1 in a) echo 1 ;; b) return 2 ;; esac; }
val=$(get a) || val=default
echo "val=$val"
val=$(get b) || val=default
echo "val=$val"
val=$(get z); echo "z=[$val] rc=$?"
x=$(get b; echo "rc=$?") ; echo "x=$x"
