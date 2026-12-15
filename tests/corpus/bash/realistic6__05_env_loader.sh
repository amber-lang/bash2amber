#!/bin/bash
# Load and validate a .env file from a temp dir
tmp=$(mktemp -d)
envfile="$tmp/.env"
cat > "$envfile" <<'ENV'
# sample config
APP_NAME="demo app"
PORT=8080
DEBUG=true
EMPTY=
BAD-KEY=1
HOST = localhost
ENV

errors=0
declare -A cfg
lineno=0
while IFS= read -r raw || [[ -n $raw ]]; do
  lineno=$((lineno + 1))
  line="${raw%%#*}"
  line="${line#"${line%%[![:space:]]*}"}"
  [[ -z $line ]] && continue
  if [[ $line =~ ^([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]]; then
    key=${BASH_REMATCH[1]}
    val=${BASH_REMATCH[2]}
    val=${val%\"}; val=${val#\"}
    cfg[$key]=$val
  else
    echo "line $lineno: invalid entry: $line" >&2
    errors=$((errors + 1))
  fi
done < "$envfile"

require() {
  local k
  for k in "$@"; do
    if [[ -z ${cfg[$k]+set} ]]; then
      echo "missing required: $k"
      errors=$((errors + 1))
    fi
  done
}
require APP_NAME PORT HOST

if [[ ${cfg[PORT]} =~ ^[0-9]+$ ]] && (( cfg[PORT] > 1024 )); then
  echo "port ok: ${cfg[PORT]}"
else
  echo "port bad"
fi
for k in APP_NAME PORT DEBUG EMPTY; do
  printf '%-9s = <%s>\n' "$k" "${cfg[$k]}"
done
echo "errors: $errors"
rm -rf "$tmp"
exit $(( errors > 0 ))
