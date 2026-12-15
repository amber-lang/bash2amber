#!/bin/bash
# Histogram of fake response codes
samples="200 200 404 200 500 301 404 200 200 503 301 404 404 404 200"

declare -A hist
total=0
for s in $samples; do
  hist[$s]=$(( ${hist[$s]:-0} + 1 ))
  total=$((total + 1))
done

max=0
for k in "${!hist[@]}"; do
  (( hist[$k] > max )) && max=${hist[$k]}
done

scale=20
bar() {
  local n=$1 width=$2 out=""
  local filled=$(( n * width / max ))
  printf -v out '%*s' "$filled" ''
  out=${out// /#}
  printf '%s' "$out"
}

printf '%-6s %-5s %-6s %s\n' CODE COUNT PCT BAR
for code in $(printf '%s\n' "${!hist[@]}" | sort -n); do
  n=${hist[$code]}
  pct=$(( n * 100 / total ))
  printf '%-6s %5d %5d%% %s\n' "$code" "$n" "$pct" "$(bar "$n" "$scale")"
done
echo "total=$total max=$max"
