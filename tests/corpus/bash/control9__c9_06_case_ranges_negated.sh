#!/bin/bash
for s in 42 abc _x 7q ""; do
  case $s in
    [0-9]*) kind=starts-digit ;;
    [!a-z]*) kind=not-lower ;;
    "") kind=empty ;;
    *) kind=other ;;
  esac
  echo "[$s] $kind"
done
