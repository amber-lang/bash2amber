#!/bin/bash
a=3; b=4
msg="sum is $((a + b)) and product is $((a * b))"
echo "$msg"
label="item-$((a))-of-$((b))"
echo "$label"
tag=$(( a * 10 ))px
echo "tag=$tag"
echo "pad:$(printf '%03d' $((a * 7)))"
s="n=$((a))$((b))"
echo "$s"
