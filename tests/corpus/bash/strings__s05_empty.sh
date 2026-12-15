#!/bin/bash
e=""
echo "[$e]"
echo "[${e}]"
echo "[" "]"
n=$(echo "")
echo "len=${#n}"
set -- "" x ""
echo "$#"
echo "[$1][$2][$3]"
