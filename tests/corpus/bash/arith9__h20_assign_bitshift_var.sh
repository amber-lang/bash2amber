#!/bin/bash
bits=3
mask=$(( (1 << bits) - 1 ))
val=$(( 45 & mask ))
echo "mask=$mask val=$val"
