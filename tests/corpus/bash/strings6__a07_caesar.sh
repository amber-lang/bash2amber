#!/bin/bash
caesar() {
  local input=$1 shift_n=$2 out="" c i
  local upper=ABCDEFGHIJKLMNOPQRSTUVWXYZ lower=abcdefghijklmnopqrstuvwxyz
  for (( i=0; i<${#input}; i++ )); do
    c=${input:i:1}
    if [[ $c == [A-Z] ]]; then
      idx=$(( ( $(printf '%d' "'$c") - 65 + shift_n ) % 26 ))
      out+=${upper:idx:1}
    elif [[ $c == [a-z] ]]; then
      idx=$(( ( $(printf '%d' "'$c") - 97 + shift_n ) % 26 ))
      out+=${lower:idx:1}
    else
      out+=$c
    fi
  done
  echo "$out"
}
enc=$(caesar "Hello, World!" 3)
echo "$enc"
caesar "$enc" 23
