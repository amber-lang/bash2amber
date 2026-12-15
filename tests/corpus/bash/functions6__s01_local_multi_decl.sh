#!/bin/bash
f() {
  local a=1 b="two words" c
  local -i n=5*2
  c="$a-$b-$n"
  echo "$c"
}
f
f
