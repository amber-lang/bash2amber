#!/bin/bash
v=7
k=$(( v > 10 ? 3 : v > 5 ? 2 : 1 ))
echo "k=$k"
