#!/bin/bash
# Tiny file-backed key-value store with get/set/delete/list
set -e
db=$(mktemp -d)/store.db
touch "$db"

kv_set() {
  local key=$1 value=$2
  kv_delete "$key" >/dev/null || true
  printf '%s=%s\n' "$key" "$value" >> "$db"
}

kv_get() {
  local key=$1 line
  while IFS='=' read -r k v; do
    if [ "$k" = "$key" ]; then
      printf '%s\n' "$v"
      return 0
    fi
  done < "$db"
  return 1
}

kv_delete() {
  local tmp="$db.tmp" found=0
  : > "$tmp"
  while IFS= read -r line; do
    if [[ ${line%%=*} == "$1" ]]; then found=1; continue; fi
    printf '%s\n' "$line" >> "$tmp"
  done < "$db"
  mv "$tmp" "$db"
  return $((1 - found))
}

kv_set name "Ada Lovelace"
kv_set lang bash
kv_set lang amber
kv_set path "/usr/local/bin:/usr/bin"

echo "lang=$(kv_get lang)"
echo "path=$(kv_get path)"
kv_delete lang && echo "deleted lang"
kv_get lang || echo "lang is gone"
kv_delete missing || echo "missing key not deleted"

echo "-- dump --"
cat "$db"
echo "-- count: $(wc -l < "$db" | tr -d ' ')"
rm -f "$db"
