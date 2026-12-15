#!/bin/bash
# Disk usage report over a generated temp tree (sizes are exact byte counts)
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT

mk() { mkdir -p "$root/$(dirname "$1")"; head -c "$2" /dev/zero > "$root/$1"; }
mk projects/alpha/main.c 1200
mk projects/alpha/util.c 300
mk projects/alpha/data/table.bin 4096
mk projects/beta/readme.md 150
mk projects/beta/assets/logo.png 2048
mk logs/app.log 9000
mk logs/old/app.1.log 500

human() {
  local b=$1
  if (( b >= 1024 )); then
    printf '%d.%dK' $((b / 1024)) $(( (b % 1024) * 10 / 1024 ))
  else
    printf '%dB' "$b"
  fi
}

total=0
while IFS= read -r -d '' f; do
  sz=$(wc -c < "$f" | tr -d ' ')
  total=$((total + sz))
  printf '%8s  %s\n' "$(human "$sz")" "${f#"$root"/}"
done < <(find "$root" -type f -print0 | sort -z)

echo "--- per directory ---"
for d in projects/alpha projects/beta logs; do
  sum=$(find "$root/$d" -type f -exec cat {} + | wc -c | tr -d ' ')
  printf '%-16s %8s\n' "$d" "$(human "$sum")"
done
echo "total: $(human "$total") ($total bytes)"
