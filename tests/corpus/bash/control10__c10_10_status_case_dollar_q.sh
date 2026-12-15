#!/bin/bash
for n in 0 1 2; do
  ( exit "$n" ) 2>/dev/null
  case $? in
    0) echo "zero" ;;
    1) echo "one" ;;
    *) echo "other:$?" ;;
  esac
done
false; r=$?
case "$r" in 1) echo "r is one";; esac
