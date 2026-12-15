#!/bin/bash
read -r -d '' -a words <<'EOT'
one two
three
EOT
echo "${#words[@]}"
echo "${words[2]}"
