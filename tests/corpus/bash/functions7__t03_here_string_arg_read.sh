#!/bin/bash
split_pair() {
  local first second
  read -r first second <<< "$1"
  echo "first=$first second=$second"
}
split_pair "key   value with spaces"
split_pair "single"
split_pair "  lead trail  "
