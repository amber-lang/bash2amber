#!/bin/bash
t=1
f=0
echo $(( t && f ))
echo $(( t || f ))
echo $(( !t ))
echo $(( !f ))
echo $(( !(3 > 2) ))
echo $(( 5 > 3 && 2 > 1 ))
echo $(( 0 || 0 ))
echo $(( 2 & 6 ))
echo $(( 2 | 4 ))
echo $(( 6 ^ 3 ))
echo $(( ~5 ))
echo $(( 1 << 4 ))
echo $(( 64 >> 3 ))
