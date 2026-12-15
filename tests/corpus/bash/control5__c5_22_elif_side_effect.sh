#!/bin/bash
calls=0
probe() { calls=$((calls+1)); [ "$1" -eq "$2" ]; }
v=3
if probe $v 1; then echo one
elif probe $v 2; then echo two
elif probe $v 3; then echo three
else echo none
fi
echo "calls=$calls"
