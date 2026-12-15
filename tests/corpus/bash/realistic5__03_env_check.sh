#!/bin/bash
# Report on a fake environment
export APP_HOME=/opt/app
export APP_LOG_LEVEL=
export APP_PORT=8080
unset APP_TOKEN

required=(APP_HOME APP_PORT APP_TOKEN)
optional=(APP_LOG_LEVEL APP_REGION)
missing=0

check_var() {
  local name=$1 kind=$2
  local value=${!name-}
  if [[ -z ${value+set} ]]; then
    status="UNSET"
  elif [[ -z $value ]]; then
    status="EMPTY"
  else
    status="ok"
  fi
  printf '%-14s %-9s %-6s %s\n' "$name" "$kind" "$status" "${value:-<none>}"
  [[ $kind == required && $status != ok ]] && missing=$((missing + 1))
}

echo "== variables =="
for v in "${required[@]}"; do check_var "$v" required; done
for v in "${optional[@]}"; do check_var "$v" optional; done

echo "== tools =="
for tool in sh cat definitely_not_a_tool; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "found: $tool"
  else
    echo "missing: $tool"
    ((missing++))
  fi
done

echo "== summary =="
if ((missing)); then
  echo "$missing problem(s) found"
  exit 1
fi
echo "all good"
