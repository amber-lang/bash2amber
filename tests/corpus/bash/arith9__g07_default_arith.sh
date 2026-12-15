#!/bin/bash
unset n
echo "${n:-$(( 3 * 4 ))}"
m=0
echo "${m:-$((7 + 1))}"
echo "${n:=$((2 + 2))} $n"
