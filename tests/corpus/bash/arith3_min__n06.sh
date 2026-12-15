#!/bin/bash
declare -i acc=0
for w in 3 5 7; do (( acc += w )); done
echo "acc=$acc"
