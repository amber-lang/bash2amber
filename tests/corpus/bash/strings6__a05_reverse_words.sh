#!/bin/bash
reverse_words() {
  local -a words=($1)
  local i res=""
  for (( i=${#words[@]}-1; i>=0; i-- )); do
    res+="${words[i]}"
    (( i > 0 )) && res+=" "
  done
  echo "$res"
}
reverse_words "one two three four"
reverse_words "single"
