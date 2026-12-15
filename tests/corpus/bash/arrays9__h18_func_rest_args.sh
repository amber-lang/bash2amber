#!/bin/bash
f() {
  local rest=("${@:2}")
  echo "${#rest[@]} ${rest[*]}"
}
f a b c d
