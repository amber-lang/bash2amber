#!/bin/bash
f() { echo "$(( 1 + 1 ))"; }
v=$(f)
echo "v=$v"
