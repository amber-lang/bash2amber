#!/bin/bash
acc=""
add() { acc+="$(printf '%03d' "$1")"; [[ -n $2 ]] && acc+="$2"; }
add 7 ,
add 42 ,
add 100
echo "$acc"
echo "${acc//,/;}"
