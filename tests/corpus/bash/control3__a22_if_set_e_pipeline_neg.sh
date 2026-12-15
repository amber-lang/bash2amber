#!/bin/bash
set -e
if ! grep -q nothing <<< "abc"; then echo "no match"; fi
! false
echo "after negated"
x=0
(( x++ )) || echo "arith zero"
echo "x=$x"
true && false || echo "chain ok"
echo "end"
