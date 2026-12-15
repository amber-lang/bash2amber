sum_lines() {
  local total=0 line
  while IFS= read -r line; do
    total=$((total + line))
  done
  echo "total=$total"
}
sum_lines <<'DATA'
10
20
12
DATA
printf '5\n6\n' | sum_lines
