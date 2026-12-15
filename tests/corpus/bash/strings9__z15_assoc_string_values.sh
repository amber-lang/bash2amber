#!/bin/bash
declare -A greet
greet[en]="Hello there"
greet[fr]="Bonjour le monde"
for k in en fr; do echo "$k -> ${greet[$k]} (${#greet[$k]})"; done
echo "${greet[de]:-missing}"
