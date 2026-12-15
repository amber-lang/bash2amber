#!/bin/bash
declare -u words=(alpha beta)
words+=(gamma)
echo "${words[*]}"
words[0]=zeta
echo "${words[0]} ${#words[@]}"
