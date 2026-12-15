#!/bin/bash
n=4
[[ $n -gt 3 ]] && size=big || size=small
echo "$size"
[[ $n -gt 9 ]] && size2=big || size2=small
echo "$size2"
flag=""
[ -n "$flag" ] && flag="set" || flag="unset"
echo "$flag"
