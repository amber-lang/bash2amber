#!/bin/bash
set -o pipefail
emit() { echo "one"; echo "two"; }
fail_mid() { cat >/dev/null; return 5; }
emit | fail_mid
echo "status=$?"
emit | sed 's/o/0/g' | tr a-z A-Z
echo "status=$?"
