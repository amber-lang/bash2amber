#!/bin/bash
buf=""
for name in "A" 'B$' "C\\D"; do
  buf+=$(printf '%s=%q;' "$name" "$name")
done
echo "$buf"
cat <<EOT
result: $buf
literal: \$buf
EOT
