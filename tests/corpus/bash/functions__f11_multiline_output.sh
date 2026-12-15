#!/bin/bash
report() {
  echo "line one"
  echo "line two"
  printf '%s\n' "line three"
}
report
out=$(report)
echo "captured lines: $(echo "$out" | wc -l)"
