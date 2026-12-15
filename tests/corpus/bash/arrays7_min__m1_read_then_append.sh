#!/bin/bash
IFS=, read -ra f <<< "a,b"
f+=("c")
echo "${f[*]}"
