#!/bin/bash
x=9223372036854775807
echo "max=$x"
y=$(( x + 1 ))
echo "wrap=$y"
z=$(( 1 << 62 ))
echo "shl=$z"
echo "mul=$(( 3037000500 * 3037000500 ))"
echo "neg=$(( -9223372036854775807 - 1 ))"
