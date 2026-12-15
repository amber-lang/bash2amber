#!/bin/bash
echo "a=$(( undefined_var + 3 ))"
echo "b=$(( undefined_var * 2 ))"
unset maybe
echo "c=$(( ${maybe:-7} + 1 ))"
x=
echo "d=$(( x ))"
(( y = 5 ))
echo "y=$y"
echo "e=$(( y++ + ++y ))"
echo "y=$y"
