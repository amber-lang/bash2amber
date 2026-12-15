#!/bin/bash
data="name=alice
age=30
city=paris"
while IFS='=' read -r key val; do
  echo "$key -> $val"
done <<< "$data"
