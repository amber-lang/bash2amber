#!/bin/bash
n=255
echo "hex=$(printf '%x' $n) oct=$(printf '%o' $n)"
echo "bin:"
s=""
m=$n
while (( m > 0 )); do
  s="$(( m % 2 ))$s"
  m=$(( m / 2 ))
done
echo "$s"
echo $(( 16#ff + 2#101 ))
echo $(( 0x1F ))
echo $(( 8#17 ))
