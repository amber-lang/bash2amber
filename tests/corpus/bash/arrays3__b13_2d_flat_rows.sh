#!/bin/bash
W=3
board=(. X O X . O O . X)
for row in 0 1 2; do
  out=""
  for col in 0 1 2; do
    out+="${board[row*W+col]}"
    (( col < 2 )) && out+="|"
  done
  echo "$out"
done
echo "cells: ${#board[@]}"
