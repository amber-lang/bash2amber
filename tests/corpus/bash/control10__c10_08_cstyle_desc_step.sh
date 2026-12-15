#!/bin/bash
for ((i=10; i>0; i-=3)); do
  printf '%02d ' "$i"
  (( i == 4 )) && { echo "stop"; break; }
done
echo
echo "i=$i"
for ((k=0; k<=12; k+=4)) do echo "k=$k"; done
