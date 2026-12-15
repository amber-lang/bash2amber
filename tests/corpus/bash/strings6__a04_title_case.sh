#!/bin/bash
title() {
  local out="" w first rest
  for w in $1; do
    first=${w:0:1}
    rest=${w:1}
    out+="${first^^}${rest,,} "
  done
  printf '%s\n' "${out% }"
}
title "the GREAT gatsby of  westEgg"
s=$(title "a b")
echo "<$s>"
