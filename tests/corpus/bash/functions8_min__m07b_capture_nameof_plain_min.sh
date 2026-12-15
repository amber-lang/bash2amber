#!/bin/bash
f() { local n=9; echo $(( 10#$n + 1 )); }
v=$(f)
echo "v=$v"
