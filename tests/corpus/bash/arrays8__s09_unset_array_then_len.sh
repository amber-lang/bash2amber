#!/bin/bash
temp=(a b c)
unset temp
echo "len=${#temp[@]}"
temp[3]=d
echo "keys=${!temp[*]} len=${#temp[@]}"
declare -a fresh=()
echo "fresh=${#fresh[@]}"
