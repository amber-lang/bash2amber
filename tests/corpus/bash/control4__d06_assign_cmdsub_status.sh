#!/bin/bash
x=$(echo hi; exit 2)
echo "a=$? [$x]"
y=`ls /nonexistent_qq 2>/dev/null`
echo "b=$? [$y]"
z=$(true) w=$(false)
echo "c=$? [$z][$w]"
declare q=$(exit 3)
echo "d=$?"
