#!/bin/bash
sentence="THE quick BROWN fox"
out=""
for w in $sentence; do out+="${w,,} "; done
echo "${out% }"
echo "${sentence,,}" "${sentence^^}"
