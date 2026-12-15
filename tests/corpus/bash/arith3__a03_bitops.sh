#!/bin/bash
x=12; y=10
echo $(( x & y ))
echo $(( x | y ))
echo $(( x ^ y ))
echo $(( ~x ))
echo $(( x << 3 ))
echo $(( 1024 >> 4 ))
echo $(( -16 >> 2 ))
mask=$(( (1 << 5) - 1 ))
echo "mask=$mask"
echo $(( 0xff & 0x0f ))
