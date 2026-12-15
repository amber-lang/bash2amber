#!/bin/bash
mul() { echo $(( $1 * $2 )); }
add() { echo $(( $1 + $2 )); }
clamp_neg() { echo $(( $1 < 0 ? 0 : $1 )); }
echo "$(add $(mul 2 3) 4)"
echo "$(clamp_neg $(add -10 3))"
echo "$(clamp_neg $(add -1 3))"
echo "$(mul "$(add 1 1)" "$(add 2 2)")"
