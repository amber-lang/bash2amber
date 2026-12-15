#!/bin/bash
let "a = 2 + 3" "b = a * 2" "c = b - a"
echo "$a $b $c"
let a+=1 b-=1
echo "$a $b"
let "z = 0" || echo "let returned nonzero"
let "d = 9" && echo "d=$d"
