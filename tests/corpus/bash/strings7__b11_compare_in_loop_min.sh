#!/bin/bash
min="zzz"
for s in mango kiwi "fig" apple; do
    [ "$s" \< "$min" ] && min=$s
done
echo "min=$min"
