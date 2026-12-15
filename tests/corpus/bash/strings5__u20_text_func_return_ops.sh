#!/bin/bash
upper() { local s=$1; echo "${s^^}"; }
lower() { local s=$1; echo "${s,,}"; }
greet() { echo "Hello, $(upper "$1") and $(lower "$2")!"; }
greet "Bob" "ALICE"
r=$(greet "x" "Y")
echo "$r" | tr 'a-z' 'A-Z'
