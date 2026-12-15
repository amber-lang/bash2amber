#!/bin/bash
IFS=, read -ra f <<< "a,b"
echo "${#f[@]}"
f+=("c")
echo "${#f[@]}"
