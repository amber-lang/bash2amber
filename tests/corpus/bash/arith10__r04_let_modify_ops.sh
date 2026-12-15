#!/bin/bash
i=1; j=5; n=20; k=3
let i++ j--
echo "i=$i j=$j"
let "k <<= 2"
echo "k=$k"
(( n /= 2 )); echo "n=$n"
(( n %= 4 )); echo "n=$n"
(( n *= -3 )); echo "n=$n"
