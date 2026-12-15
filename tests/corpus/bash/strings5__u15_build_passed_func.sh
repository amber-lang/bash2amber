#!/bin/bash
add_line() { local -n buf=$1; buf+="$2"$'\n'; }
report=""
add_line report "first"
add_line report "second item"
printf '%s' "$report"
echo "len=${#report}"
