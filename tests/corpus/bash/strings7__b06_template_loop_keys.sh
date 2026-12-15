#!/bin/bash
T="x={X} y={Y} z={Z}"
X=1; Y=two; Z="three words"
keys=(X Y Z)
for k in "${keys[@]}"; do
    val=${!k}
    T=${T//\{$k\}/$val}
done
echo "$T"
