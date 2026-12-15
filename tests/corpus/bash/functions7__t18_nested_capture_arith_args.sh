#!/bin/bash
inc() { echo $(( $1 + 1 )); }
double() { echo $(( $1 * 2 )); }
v=$(double "$(inc 4)")
echo "v=$v"
echo "w=$(( $(double 3) + $(inc $(double 2)) ))"
