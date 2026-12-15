#!/bin/bash
line="alpha:beta:gamma:delta"
IFS=: read -r a b c <<< "$line"
echo "a=$a b=$b c=$c"
