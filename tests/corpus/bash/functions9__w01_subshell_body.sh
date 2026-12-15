#!/bin/bash
inc() ( x=$1; echo $((x+1)) )
y=$(inc 4)
echo "y=$y"
x=10
inc 1
echo "x=$x"
