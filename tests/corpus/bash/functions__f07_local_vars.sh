#!/bin/bash
x=outer
f() {
  local x=inner
  echo "in f: $x"
}
f
echo "after f: $x"
