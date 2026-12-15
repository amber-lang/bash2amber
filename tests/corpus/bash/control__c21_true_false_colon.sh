#!/bin/bash
: ${X:=default}
echo "X=$X"
if :; then echo "colon true"; fi
true; echo "true=$?"
false; echo "false=$?"
while false; do echo never; done
if true; then echo yes; fi
x=$(false || echo fallback); echo "$x"
