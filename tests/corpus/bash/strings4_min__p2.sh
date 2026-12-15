#!/bin/bash
f() {
  local PATH="$1"
  echo "$2"
  echo "${#PATH}"
}
f "/x/y" "bob"
