#!/bin/bash
build_row() {
  local out=""
  for w in "$@"; do
    out+="[$w]"
  done
  echo "$out"
}
r=$(build_row alpha beta gamma)
echo "row=$r"
echo "len=${#r}"
