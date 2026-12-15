#!/bin/bash
fill() {
  local -a items=(x y z)
  items+=(w)
  echo "${#items[@]} ${items[*]}"
}
fill
fill
