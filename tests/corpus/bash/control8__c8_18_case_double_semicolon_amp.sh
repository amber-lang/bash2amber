#!/bin/bash
for v in apple banana cherry; do
  case $v in
    a*) echo "A:$v" ;;&
    *an*) echo "AN:$v" ;;&
    c*) echo "C:$v" ;;
    *) echo "other" ;;
  esac
done
