#!/bin/bash
rows=("alice:30:paris" "bob:25:rome" "carol:41:oslo")
for row in "${rows[@]}"; do
  IFS=: read -r name age city <<< "$row"
  echo "$name is $age and lives in $city"
  if (( age > 28 )); then
    echo "  older group"
  fi
done
