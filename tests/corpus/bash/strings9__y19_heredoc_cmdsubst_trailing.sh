#!/bin/bash
t=$(cat <<'EOT'
first

last
EOT
)
echo "[$t]"
echo "${#t}"
