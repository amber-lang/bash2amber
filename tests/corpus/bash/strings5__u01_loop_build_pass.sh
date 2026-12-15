#!/bin/bash
out=""
for w in alpha beta "gamma delta"; do
  out="$out[$w]"
done
show() { echo "got: $1"; }
show "$out"
