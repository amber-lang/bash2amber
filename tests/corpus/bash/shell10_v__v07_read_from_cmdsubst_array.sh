#!/bin/bash
IFS=$' \t\n' read -r -a fields <<< "$(echo  one   two three)"
echo "n=${#fields[@]} f1=${fields[1]}"
read -r -a nums <<< "$(seq 3)"
echo "sum=$(( nums[0] + nums[1] + nums[2] ))"
