#!/bin/bash
for n in 7 42 100; do
  printf -v padded '%03d' "$n"
  [ "$padded" \< "050" ] && echo "$padded less" || echo "$padded notless"
done
