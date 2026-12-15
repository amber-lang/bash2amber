#!/bin/bash
set -euo pipefail
count=0
bump() {
  count=$((count + 1))
  [[ $count -lt 3 ]]
}
while bump; do
  echo "tick $count"
done
echo "final $count"
