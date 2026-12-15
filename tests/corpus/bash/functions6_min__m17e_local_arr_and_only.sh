#!/bin/bash
f() {
  local -a items=(one two) && echo "${#items[@]}"
}
f
