#!/bin/bash
f() { echo $(( 10#1 + 1 )); }
v=$(f)
echo "v=$v"
