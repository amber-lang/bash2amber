#!/bin/bash
pick() {
  local -a items=("$@")
  local idx=$(( ${#items[@]} / 2 ))
  echo "${items[idx]} ${items[$(( idx - 1 ))]}"
}
pick a b c d e f
pick x y z
