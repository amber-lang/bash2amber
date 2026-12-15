#!/bin/bash
double() { echo $(( $1 * 2 )); }
add() { echo $(( $1 + $2 )); }
r=$(add "$(double 3)" "$(double 4)")
echo "r=$r"
echo "chain: $(double $(add 1 2))"
