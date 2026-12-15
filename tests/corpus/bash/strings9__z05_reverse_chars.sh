#!/bin/bash
s="stressed"
r=""
for ((i=${#s}-1; i>=0; i--)); do r+="${s:i:1}"; done
echo "$r"
