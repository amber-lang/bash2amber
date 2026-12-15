#!/bin/bash
IFS=$'\t' read -r -a f <<< $'a\tb c\td'
echo "${#f[@]}"
echo "${f[1]}"
