#!/bin/bash
classify() {
  local n=$1
  echo $(( n < 0 ? -1 : n == 0 ? 0 : 1 ))
}
for v in -5 0 12; do echo "$v:$(classify $v)"; done
clamp() { local v=$1 lo=$2 hi=$3; (( v < lo )) && v=$lo; (( v > hi )) && v=$hi; echo "$v"; }
echo "$(clamp 15 0 10) $(clamp -3 0 10) $(clamp 4 0 10)"
