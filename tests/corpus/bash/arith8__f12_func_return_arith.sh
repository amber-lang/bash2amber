#!/bin/bash
square() { return $(( $1 * $1 )); }
square 7
r=$?
echo "r=$r"
square 20
echo "r=$? "
half() { echo $(( $1 / 2 )); }
v=$(half 9)
(( v == 4 )) && echo "half ok $v"
