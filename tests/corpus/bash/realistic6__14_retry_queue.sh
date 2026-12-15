#!/bin/bash
# Retry a flaky command using a counter file, with exponential-looking backoff labels
state=$(mktemp)
echo 0 > "$state"
flaky() {
  local n
  n=$(cat "$state")
  n=$((n + 1))
  echo "$n" > "$state"
  if (( n < 3 )); then
    echo "attempt $n: failed" >&2
    return 1
  fi
  echo "attempt $n: ok"
  return 0
}

retry() {
  local max=$1; shift
  local attempt=1 delay=1
  until "$@"; do
    if (( attempt >= max )); then
      echo "giving up after $attempt attempts"
      return 1
    fi
    echo "  wait ${delay}s before retry"
    attempt=$((attempt + 1))
    delay=$((delay * 2))
  done
  echo "succeeded after $attempt"
}

retry 5 flaky && echo "outer ok"
echo 0 > "$state"
retry 2 flaky || echo "outer failed with $?"
rm -f "$state"
