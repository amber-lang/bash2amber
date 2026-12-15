#!/bin/bash
x=0
(( x ))
echo "status of (( 0 )): $?"
(( x++ ))
echo "status of (( x++ )) with x=0: $? x=$x"
(( x += 5 ))
echo "status of (( x += 5 )): $? x=$x"
(( x > 100 ))
echo "status of (( x > 100 )): $?"
if (( x == 6 )) && (( x < 10 )); then
    echo "range ok"
fi
