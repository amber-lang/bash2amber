#!/bin/bash
x=0
(( x++ ))
echo "status1=$? x=$x"
(( x++ )) || echo "zero-status-branch"
echo "x=$x"
y=$(( x++ ))
echo "y=$y x=$x"
z=$(( ++x ))
echo "z=$z x=$x"
