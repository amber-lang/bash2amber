#!/bin/bash
set -o pipefail
echo "x" | grep -q nomatch | cat
echo "rc=$?"
set +o pipefail
echo "x" | grep -q nomatch | cat
echo "rc2=$?"
