#!/bin/bash
data=$(printf 'one\0two words\0three\0')
while IFS= read -r -d '' item; do
  echo "<$item>"
done < <(printf '%s' "$data")
echo "rc=$?"
