#!/bin/bash
v=$(printf 'a\tb\\c $d "e"\n')
echo "$v"
printf '%s|\n' "$v"
n=$(echo '*.txt')
echo "$n"
