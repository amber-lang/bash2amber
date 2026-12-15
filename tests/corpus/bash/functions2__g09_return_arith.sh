#!/bin/bash
code() {
  local x=$1
  return $((x * 2 + 1))
}
code 0; echo "c0=$?"
code 3; echo "c3=$?"
code 10; echo "c10=$?"
