#!/bin/bash
f() {
  local x=1 && echo "x=$x"
  echo "$x"
}
f
