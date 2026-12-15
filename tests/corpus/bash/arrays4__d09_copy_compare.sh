#!/bin/bash
a=(x y z)
b=("${a[@]}")
if [[ "${a[*]}" == "${b[*]}" ]]; then echo same; else echo differ; fi
b[1]=Q
if [[ "${a[*]}" == "${b[*]}" ]]; then echo same; else echo differ; fi
echo "${a[1]} ${b[1]}"
