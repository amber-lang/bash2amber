#!/bin/bash
f() {
  local -a items=(one two)
  items+=("three")
  echo "${#items[@]}"
}
f
