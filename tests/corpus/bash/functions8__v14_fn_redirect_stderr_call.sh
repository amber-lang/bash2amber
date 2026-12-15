#!/bin/bash
noisy() {
  echo "to out"
  echo "to err" >&2
  return 0
}
noisy 2>/dev/null
echo "---"
out=$(noisy 2>&1)
echo "captured=[$out]"
noisy >/dev/null
