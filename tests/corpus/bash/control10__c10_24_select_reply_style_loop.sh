#!/bin/bash
opts=(start stop quit)
for reply in 2 9 3; do
  if [[ $reply =~ ^[0-9]+$ ]] && (( reply >= 1 && reply <= ${#opts[@]} )); then
    choice=${opts[reply-1]}
  else
    echo "invalid: $reply"; continue
  fi
  echo "chose $choice"
  [[ $choice == quit ]] && break
done
echo "bye"
