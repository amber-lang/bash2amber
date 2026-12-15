#!/bin/bash
a=+5
b=$(( a + +2 ))
c=$(( a - -2 ))
echo "$b $c"
