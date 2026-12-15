#!/bin/bash
a=(one two)
b=(three)
a=("${a[@]}" "${b[@]}" four)
a=("${a[@]//o/0}")
echo "${a[*]}"
a=("${a[@]^^}")
echo "${a[*]}"
