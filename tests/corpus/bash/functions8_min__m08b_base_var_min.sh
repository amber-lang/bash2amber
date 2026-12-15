#!/bin/bash
f() { n=9; echo $(( 10#$n )); }
v=$(f)
echo "v=$v"
