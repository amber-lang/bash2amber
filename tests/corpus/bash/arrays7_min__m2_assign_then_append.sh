#!/bin/bash
f=(a b)
f+=("c")
echo "${f[*]}"
