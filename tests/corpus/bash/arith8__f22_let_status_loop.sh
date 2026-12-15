#!/bin/bash
n=5
let "n = n - 1" && echo "a $n"
let "n = n - 4" || echo "b $n"
let "0" ; echo "let0=$?"
let "n" ; echo "letn=$?"
let "z = 2 * 0" ; echo "z=$z st=$?"
