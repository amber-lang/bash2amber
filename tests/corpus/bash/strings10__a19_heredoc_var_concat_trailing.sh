#!/bin/bash
name="World"
out=$(cat <<EOT
Hello, $name!
  Indented line
EOT
)
echo "$out" | cat -n
echo "len=${#out}"
