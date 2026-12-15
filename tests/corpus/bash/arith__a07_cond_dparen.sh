#!/bin/bash
a=3
b=10
if (( a < b )); then
  echo "a less"
fi
if (( a >= b )); then
  echo "wrong"
else
  echo "a not >= b"
fi
if (( a == 3 && b != 4 )); then echo both; fi
if (( a > 5 || b > 5 )); then echo either; fi
if (( !(a > 5) )); then echo notbig; fi
(( a <= 3 )) && echo "le ok"
(( b > 100 )) || echo "not gt 100"
