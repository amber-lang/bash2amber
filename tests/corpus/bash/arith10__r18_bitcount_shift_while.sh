#!/bin/bash
n=37; c=0
while (( n >>= 1 )); do c=$((c+1)); done
echo "bits_after=$c n=$n"
v=255; ones=0
while (( v )); do (( ones += v & 1, v >>= 1 )); done
echo "ones=$ones"
