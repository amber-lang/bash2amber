#!/bin/bash
a=4
b=$[ a * 3 + 2 ]
echo "$b"
c=$[ b / 2 ]
echo $c
echo $[ (a + b) * 2 ]
