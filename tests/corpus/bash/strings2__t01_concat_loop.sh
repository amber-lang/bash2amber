#!/bin/bash
build() {
  local out=""
  local i
  for i in a b c; do
    out+="[$i]"
    out+=-
  done
  echo "$out"
}
build
r=$(build)
echo "len=${#r}"
