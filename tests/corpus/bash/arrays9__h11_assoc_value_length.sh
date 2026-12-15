#!/bin/bash
declare -A m=([name]="hello world")
echo "${#m[name]}"
echo "${m[missing]:-none}"
echo "${#m[@]}"
