#!/bin/bash
read_config() {
  local key val
  while read -r key val; do
    [[ -z $key || $key == \#* ]] && continue
    printf '%s=%s\n' "${key,,}" "$val"
  done
}
read_config <<'CFG'
# comment
NAME Alice
  AGE 30
CFG
