#!/bin/bash
f1() { echo hi; [ 1 -eq 2 ]; }
f1 >/dev/null
echo "f1=$?"
f2() { if [ -n "x" ]; then return 5; fi; echo never; }
f2
echo "f2=$?"
f3() { for i in 1 2; do [ $i -eq 2 ] && return 6; done; return 0; }
f3; echo "f3=$?"
f4() { :; }
f4; echo "f4=$?"
