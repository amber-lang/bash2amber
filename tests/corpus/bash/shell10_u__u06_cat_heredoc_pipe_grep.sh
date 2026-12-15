#!/bin/bash
cat <<EOF2 | grep -n 'b' | sed 's/^/> /'
apple
banana
cherry
EOF2
