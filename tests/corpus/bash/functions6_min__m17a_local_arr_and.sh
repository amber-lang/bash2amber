#!/bin/bash
f() {
  local -a items=(one two) && echo "${#items[@]}"
  items+=("three")
  echo "${#items[@]}"
}
f
