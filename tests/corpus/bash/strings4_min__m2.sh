#!/bin/bash
IFS=":"
read -ra parts <<< "a:b:c"
echo "${#parts[@]}"
