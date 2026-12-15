#!/bin/bash
a=(x y)
[[ -v a[1] ]] && echo set1
echo "${a[@]}"
