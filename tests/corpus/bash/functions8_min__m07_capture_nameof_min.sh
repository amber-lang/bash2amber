#!/bin/bash
g() { echo "009"; }
f() { local n; n=$(g); echo $(( 10#$n + 1 )); }
v=$(f)
echo "v=$v"
