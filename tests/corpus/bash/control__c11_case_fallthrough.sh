#!/bin/bash
x=b
case $x in
  a) echo "A" ;;
  b) echo "B"
     ;&
  c) echo "C (fell through)"
     ;;
  d) echo "D" ;;
esac
y=apple
case $y in
  a*) echo "starts with a"
      ;;&
  *le) echo "ends with le"
      ;;&
  *) echo "default-ish" ;;
esac
