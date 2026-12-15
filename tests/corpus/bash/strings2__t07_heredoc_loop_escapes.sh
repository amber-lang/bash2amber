#!/bin/bash
for i in 1 2; do
  cat <<EOF2
row $i: \$HOME is not expanded, but $i is
path=\\tmp \"q\"
EOF2
done
