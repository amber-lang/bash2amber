#!/bin/bash
data="name=ann
age=31
city=oslo"
while IFS='=' read -r key val; do
  case "$key" in
    name) echo "N:${val^^}" ;;
    age) echo "A:$((val+1))" ;;
    *) echo "other:$key:$val" ;;
  esac
done <<< "$data"
