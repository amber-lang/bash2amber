#!/bin/bash
a=007
b=08
echo $(( a + 1 ))
echo $(( 10#$b + 1 ))
if (( a == 7 )); then echo "a equals 7"; fi
if [[ $a -eq 7 ]]; then echo "test eq ok"; fi
c=" 12 "
echo $(( c + 1 ))
