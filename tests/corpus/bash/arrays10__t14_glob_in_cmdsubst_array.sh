#!/bin/bash
cd "$(mktemp -d)" || exit 1
touch a.txt b.txt c.log
files=( $(echo *.txt) )
echo "${#files[@]}: ${files[*]}"
logs=( *.log )
echo "${logs[0]}"
none=( *.zip )
echo "${#none[@]} ${none[0]}"
