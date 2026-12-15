#!/bin/bash
c=0
((c++))
((c++))
((++c))
echo "c=$c"
((c--))
((--c))
echo "c=$c"
echo $((c++))
echo "after=$c"
echo $((++c))
