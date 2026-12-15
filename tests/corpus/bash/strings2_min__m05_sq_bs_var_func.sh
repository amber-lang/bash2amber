#!/bin/bash
wrap() {
  local v="$1"
  printf "%s\n" '\'"$v"'\'
}
wrap "a b"
