#!/bin/bash
get_path() { echo "/usr/local/share/doc/readme.txt"; }
p=$(get_path)
echo "${p##*/} ${p%/*} ${p:5:5} ${#p}"
echo "${p%%/*}|${p#*/}"
