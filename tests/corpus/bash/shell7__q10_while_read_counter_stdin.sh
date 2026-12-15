#!/bin/bash
total=0
blank=0
while IFS= read -r line; do
  if [ -z "$line" ]; then
    blank=$((blank + 1))
    continue
  fi
  total=$((total + ${#line}))
done <<< "$(printf 'abc\n\nhello\n\n')"
echo "total=$total blank=$blank"
