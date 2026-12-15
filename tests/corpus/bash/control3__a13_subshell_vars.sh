#!/bin/bash
x=1
( x=2; y=9; echo "in $x $y" )
echo "out $x ${y:-unset}"
( cd /; cnt=0; for i in 1 2 3; do cnt=$((cnt+i)); done; echo "sub cnt=$cnt" )
echo "cnt=${cnt:-none}"
