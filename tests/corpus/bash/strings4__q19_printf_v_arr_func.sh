#!/bin/bash
fmt_list() {
  local -a out=()
  local x
  for x in "$@"; do
    printf -v line '%-6s|' "$x"
    out+=("$line")
  done
  printf '%s\n' "${out[@]}"
}
fmt_list ab cde
