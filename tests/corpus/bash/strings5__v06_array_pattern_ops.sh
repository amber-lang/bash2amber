#!/bin/bash
fruits=(apple banana cherry)
echo "${fruits[@]/#/pre-}"
echo "${fruits[@]/%/.txt}"
echo "${fruits[@]//a/A}"
echo "${fruits[@]^}"
printf '%s,' "${fruits[@]:1}"; echo
