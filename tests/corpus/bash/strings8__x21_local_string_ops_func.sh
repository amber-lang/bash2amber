#!/bin/bash
trim_all() {
  local IFS=' ' out="" word
  for word in $1; do out="$out${out:+,}${word,,}"; done
  printf '%s\n' "$out"
}
trim_all "  Alpha   BETA gamma "
trim_all ""
