#!/bin/bash
parse() {
  local s=$1
  if [[ $s =~ ^([0-9]+)\.([0-9]+)$ ]]; then
    whole=${BASH_REMATCH[1]}; frac=${BASH_REMATCH[2]}
    echo "int=$whole frac=$frac scaled=$(( whole * 10 + 10#${frac:0:1} ))"
  elif [[ $s =~ ^[0-9]+$ ]]; then
    echo "int=$s"
  else
    echo "invalid '$s'"
  fi
}
parse 3.5
parse 42
parse 7.25
parse abc
