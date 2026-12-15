#!/bin/bash
set -o pipefail
yes | head -n 3
echo "rc=$?"
seq 1 5 | head -n 2 | cat
echo "rc2=${PIPESTATUS[*]}"
