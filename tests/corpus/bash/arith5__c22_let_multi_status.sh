#!/bin/bash
let "a = 5 * 2" "b = a - 3"
echo "a=$a b=$b"
let "c = 0"
echo "let status: $?"
if let "a > 8"; then echo "a big"; fi
let "d = a++ + ++a"
echo "d=$d a=$a"
