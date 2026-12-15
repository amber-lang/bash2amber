#!/bin/bash
set -u
sp=()
sp[2]=c
sp[5]=f
for k in "${!sp[@]}"; do echo "$k=${sp[$k]}"; done
echo "len=${#sp[@]}"
echo "d=${sp[3]-missing}"
