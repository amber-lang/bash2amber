#!/bin/bash
x=0
(( x )) || echo "x false"
(( x + 1 )) && echo "x+1 true"
(( 0 )); echo "st=$?"
(( 2 > 1 )); echo "st=$?"
! (( x == 0 )) && echo "negated"
