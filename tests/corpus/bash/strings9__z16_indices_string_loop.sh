#!/bin/bash
arr=(alpha beta gamma)
for i in "${!arr[@]}"; do echo "$i:${arr[i]^}"; done
echo "${arr[*]: -2}"
