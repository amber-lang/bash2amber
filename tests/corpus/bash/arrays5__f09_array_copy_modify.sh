#!/bin/bash
orig=(a b c)
copy=("${orig[@]}")
copy[1]=B
copy+=(d)
echo "${orig[*]} | ${copy[*]}"
