#!/bin/bash
f() { echo $(( 10#9 )); }
v=$(f)
echo "v=$v"
