#!/bin/bash
upper() { tr '[:lower:]' '[:upper:]'; }
prefix() { local p=$1; while IFS= read -r line; do printf '%s%s\n' "$p" "$line"; done; }
printf 'one\ntwo\n' | upper | prefix '> '
echo "hi there" | prefix '# ' | upper
