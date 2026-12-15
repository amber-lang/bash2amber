#!/bin/bash
set -euo pipefail
producer() { printf 'x\ny\n'; return 3; }
consume() { wc -l; }
n=$(producer | consume)
echo "n=$n"
echo "unreachable"
