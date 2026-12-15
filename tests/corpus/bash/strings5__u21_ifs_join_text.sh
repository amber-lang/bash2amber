#!/bin/bash
items=(a "b c" d)
IFS=,
joined="${items[*]}"
unset IFS
echo "$joined"
echo "${items[*]:0:2}"
s="x:y::z"
IFS=: read -r -a f <<< "$s"
echo "${#f[@]} [${f[2]}]"
