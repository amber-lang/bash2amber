#!/bin/bash
x=7
if (( x > 5 )); then echo "gt5"; else echo "le5"; fi
if (( x % 2 )); then echo odd; else echo even; fi
while (( x > 0 )); do x=$((x - 3)); done; echo "x=$x"
until (( x >= 4 )); do x=$((x + 2)); done; echo "x=$x"
