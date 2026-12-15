#!/bin/bash
add_item() { printf -v "$1" '%s%s;' "${!1}" "$2"; }
acc=""
for w in x y z; do
  add_item acc "$w"
done
echo "$acc"
