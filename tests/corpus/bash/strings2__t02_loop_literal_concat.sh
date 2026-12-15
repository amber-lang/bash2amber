#!/bin/bash
fmt() {
  s="item"
  n=0
  while [ $n -lt 3 ]; do
    s="$s-$n"
    n=$((n+1))
  done
  echo "$s"
}
fmt
x=$(fmt)
echo "got: $x"
