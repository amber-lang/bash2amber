#!/bin/bash
d=$(mktemp -d)
cat > "$d/lib.sh" <<'LIB'
greet() { echo "hello $1"; }
LIB
source "$d/lib.sh"
greet world
. "$d/lib.sh" && greet again
