#!/bin/bash
f() { local n=9; echo $(( $n + 1 )); }
v=$(f)
echo "v=$v"
