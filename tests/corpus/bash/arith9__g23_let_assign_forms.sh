#!/bin/bash
let x=0x10 y=010 z=2#11
echo "$x $y $z"
let "w = x + y" "v = w / 4"
echo "$w $v"
let x++ y--
echo "$x $y"
