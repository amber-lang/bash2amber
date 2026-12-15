#!/bin/bash
classify() {
  case "$1" in
    a|e|i|o|u) echo vowel; ;&
    y) echo maybe ;;
    b|c|d|f|g) echo cons-early ;;&
    [h-z]*) echo late-letter ;;
    *) echo other ;;
  esac
}
classify a
classify y
classify g
classify hello
classify 9
