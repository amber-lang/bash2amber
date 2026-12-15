#!/bin/bash
f() {
  local x=$(false)
  echo "rc=$? x=[$x]"
  local y
  y=$(printf 'abc\n'; exit 4)
  echo "rc2=$? y=[$y]"
}
f
