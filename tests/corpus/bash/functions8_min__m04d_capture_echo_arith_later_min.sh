#!/bin/bash
f() { local n=1; echo $(( n + 1 )); echo done; }
v=$(f)
echo "v=$v"
