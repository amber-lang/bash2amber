#!/bin/bash
run_tool() {
  shift
  printf 'arg:[%s]\n' "$@"
}
wrapper() {
  run_tool "$@" -- --literal
}
wrapper -x "a b" c
