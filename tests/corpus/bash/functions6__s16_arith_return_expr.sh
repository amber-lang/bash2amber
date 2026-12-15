#!/bin/bash
score() {
  local a=$1 b=$2
  return $(( (a + b) % 256 ))
}
score 100 200
echo "rc=$?"
score 1 2
echo "rc=$?"
