#!/bin/bash
e=""
(( e == 0 )) && echo "empty is 0"
echo "$(( e + 5 ))"
if [ -z "$e" ] || (( e > 3 )); then echo "guard ok"; fi
