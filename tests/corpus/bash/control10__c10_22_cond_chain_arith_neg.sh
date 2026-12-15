#!/bin/bash
a=3 b=7
if (( a > b )) || (( b - a == 4 )) && [[ $a == 3 ]]; then echo "yes1"; fi
if ! (( a == b )) && ! [ "$a" = "$b" ]; then echo "yes2"; fi
(( a > 10 )) || echo "a small"
(( b % 2 )) && echo "b odd"
(( a == 3 )) && (( b == 7 )) && echo "both"
