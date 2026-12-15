#!/bin/bash
x=-3
y=$(( -x ))
z=$(( ~x ))
w=$(( !x ))
echo "$y $z $w"
