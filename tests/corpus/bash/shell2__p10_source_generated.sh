#!/bin/bash
cat > gen.sh <<'INNER'
GREETING="hi there"
COUNT=3
greet() { echo "greet $1"; }
INNER
. ./gen.sh
greet "$GREETING"
echo "count=$COUNT"
