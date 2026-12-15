#!/bin/bash
declare -A m=([k]=1)
key=k
[[ -v m[$key] ]] && echo yes
