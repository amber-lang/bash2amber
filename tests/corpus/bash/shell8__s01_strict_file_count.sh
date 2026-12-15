#!/bin/bash
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
printf 'ERROR a\nINFO b\nERROR c\n' > app.log
errs=$(grep -c ERROR app.log)
echo "errors=$errs"
infos=$(grep -c INFO app.log || true)
echo "infos=$infos"
none=$(grep -c WARN app.log || true)
echo "warns=$none"
