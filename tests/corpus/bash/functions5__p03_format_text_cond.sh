#!/bin/bash
fmt_money() {
  local cents=$1
  printf '$%d.%02d' $((cents / 100)) $((cents % 100))
}
fmt_pad() { printf '%-8s|' "$1"; }
total=0
for amt in 250 1999 5; do
  total=$((total + amt))
  if [ "$(fmt_money "$amt")" = '$2.50' ]; then
    echo "exact match for 250"
  fi
done
echo "total: $(fmt_money $total)"
[ -n "$(fmt_pad x)" ] && echo "padded: $(fmt_pad ab)"
