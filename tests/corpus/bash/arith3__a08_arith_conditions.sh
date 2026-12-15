#!/bin/bash
v=0
if (( v )); then echo nonzero; else echo zero; fi
(( v == 0 )) && echo "v is 0"
(( v > 3 )) || echo "not greater"
w=-1
if (( w < 0 )); then echo "neg"; fi
while (( w < 2 )); do w=$(( w + 1 )); done
echo "w=$w"
