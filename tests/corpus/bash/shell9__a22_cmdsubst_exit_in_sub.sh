#!/bin/bash
out=$(echo partial; exit 3; echo never)
echo "rc=$? out=[$out]"
val=$(printf 'a\nb\n' | sed -n 2p)
echo "val=$val"
x=$(false) || echo "fallback"
echo "x=[$x]"
