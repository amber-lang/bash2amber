#!/bin/bash
set -- 3 1 4 1 5
total=0
while (( $# > 0 )); do
  total=$((total + $1))
  shift
  (( total > 8 )) && break
done
echo "total=$total left=$#"
set -- a b c
while (( $# )); do printf '[%s]' "$1"; shift; done; echo
