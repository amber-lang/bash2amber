#!/bin/bash
while IFS= read -r line; do
  echo "got: $line"
done < <(printf '%s\n' alpha beta gamma)
