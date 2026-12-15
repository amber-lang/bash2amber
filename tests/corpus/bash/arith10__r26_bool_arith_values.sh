#!/bin/bash
t=$(( 3 > 2 )); f=$(( 3 < 2 ))
echo "t=$t f=$f not=$((!0)) $((!5))"
x=$((t && f)); y=$((t || f)); echo "x=$x y=$y"
echo $(( (t ? 10 : 20) + f ))
