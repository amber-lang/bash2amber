#!/bin/bash
rec='id=7;name=Ann Lee;tags=x,y'
name=$(echo "$rec" | cut -d';' -f2 | cut -d= -f2)
echo "name=[$name]"
tags=$(printf '%s' "$rec" | tr ';' '\n' | grep '^tags=' | cut -d= -f2 | tr ',' ' ')
echo "tags=[$tags]"
echo "$rec" | awk -F';' '{ split($2, kv, "="); print kv[1] ":" kv[2] }'
