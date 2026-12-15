#!/bin/bash
v=$(printf '%s' "it's \"quoted\"")
echo "$v"
w=$(echo "$v" | sed "s/'/Q/g")
echo "$w"
echo "$(echo "$(echo "deep $v")")"
