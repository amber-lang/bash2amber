#!/bin/bash
mapfile -t f <<< "a
b"
f+=("c")
echo "${f[*]}"
