#!/bin/bash
read line <<< 'a\tb \\ end'
echo "$line"
read -r line <<< 'a\tb \\ end'
echo "$line"
printf '%s\n' "${line//\\/SL}"
