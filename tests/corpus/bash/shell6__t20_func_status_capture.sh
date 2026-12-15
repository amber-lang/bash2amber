#!/bin/bash
probe() {
  grep -q needle "$1" 2>/dev/null
  return $?
}
f() {
  grep x nosuch_zz 2>/dev/null
  return 2
}
out=$(f)
echo "rc=$? out=[$out]"
if probe /etc/hostname_nope; then echo "yes"; else echo "probe rc=$?"; fi
local_test() {
  local res
  res=$(printf 'abc' | tr a A) || echo "failed"
  echo "res=$res"
}
local_test
