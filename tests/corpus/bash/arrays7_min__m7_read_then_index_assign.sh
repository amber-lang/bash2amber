#!/bin/bash
IFS=, read -ra f <<< "a,b"
f[0]=z
echo "${f[*]}"
