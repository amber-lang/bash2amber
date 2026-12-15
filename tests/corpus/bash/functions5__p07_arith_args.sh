#!/bin/bash
square() { result=$(( $1 * $1 )); }
add3() { local a=$1 b=$2 c=$3; echo $((a + b + c)); }
for i in 1 2 3; do
  square $((i + 1))
  echo "square of $((i + 1)) = $result"
done
x=7
echo "add3: $(add3 $((x * 2)) $((x - 10)) $((x % 4)))"
neg=$(( -x ))
echo "neg=$neg"
square "$((neg))"
echo "result=$result"
