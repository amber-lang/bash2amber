#!/bin/bash
hello() {
  local name=${1:-stranger}
  local punct=${2:-!}
  echo "hi $name$punct"
}
hello
hello Bob
hello Eve ?
