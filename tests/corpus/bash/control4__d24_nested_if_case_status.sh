#!/bin/bash
x=3
if [ $x -gt 1 ]; then
  case $x in
    3) if false; then echo a; fi ;;
    *) echo b ;;
  esac
  echo "inner=$?"
else
  echo else
fi
echo "outer=$?"
