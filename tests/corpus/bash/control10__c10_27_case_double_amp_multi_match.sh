#!/bin/bash
for w in apple banana cherry; do
  case $w in
    a*) echo "A-word $w" ;;&
    *an*) echo "has an: $w" ;;&
    c*) echo "C-word $w" ;;
    *) echo "fallback $w" ;;
  esac
done
