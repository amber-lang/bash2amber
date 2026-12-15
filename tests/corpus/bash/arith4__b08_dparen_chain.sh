#!/bin/bash
x=3
(( x > 2 )) && echo "big" || echo "small"
(( x < 2 )) || (( x == 3 )) && echo "chain ok"
(( x++ )) && echo "post-incr x=$x"
(( x-- > 100 )) || echo "x=$x"
