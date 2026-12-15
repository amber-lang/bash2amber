#!/bin/bash
n=9
f() { echo $(( 10#$n )); }
v=$(f)
echo "v=$v"
