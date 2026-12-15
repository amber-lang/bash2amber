#!/bin/bash
mode=$1
if [ "$mode" = fast ]; then
  speed=10
  label="quick"
elif [ "$mode" = slow ]; then
  speed=2
fi
echo "speed=${speed:-unset} label=${label:-none}"
