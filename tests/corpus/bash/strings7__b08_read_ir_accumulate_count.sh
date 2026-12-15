#!/bin/bash
data="one
two two
three three three"
n=0; joined=""
while IFS= read -r ln; do
    n=$((n+1))
    joined="$joined|$ln"
done <<EOT
$data
EOT
echo "$n: $joined"
