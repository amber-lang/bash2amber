#!/bin/bash
# Resolve a package install order from a fake manifest; detects cycles
manifest='app: web db
web: http json
db: json
http:
json:
cli: app log
log:'

declare -A requires
declare -a names
while IFS=: read -r pkg rest; do
  [ -z "$pkg" ] && continue
  names+=("$pkg")
  requires[$pkg]=$(echo $rest)
done <<< "$manifest"

declare -A state
declare -a out
visit() {
  local p=$1 dep
  case ${state[$p]:-} in
    done) return 0 ;;
    visiting) echo "cycle at $p" >&2; return 1 ;;
  esac
  state[$p]=visiting
  for dep in ${requires[$p]}; do
    if [ -z "${requires[$dep]+x}" ]; then
      echo "unknown dependency '$dep' of '$p'" >&2
      return 1
    fi
    visit "$dep" || return 1
  done
  state[$p]=done
  out+=("$p")
}

rc=0
for n in "${names[@]}"; do
  visit "$n" || { rc=$?; break; }
done
echo "install order: ${out[*]}"
echo "count: ${#out[@]} rc=$rc"

requires[json]="app"
state=()
out=()
visit app
echo "after cycle injection rc=$?"
exit "$rc"
