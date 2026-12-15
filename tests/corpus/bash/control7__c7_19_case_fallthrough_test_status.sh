#!/bin/bash
for v in 1 two 3 ""; do
  case $v in
    [0-9]) [ "$v" -gt 2 ]; echo "numeric $v status=$?" ;;
    t*) test -n "$v"; echo "t-word status=$?" ;;
    "") echo "empty"; ! true; echo "neg=$?" ;;
    *) echo "other $v" ;;
  esac
done
