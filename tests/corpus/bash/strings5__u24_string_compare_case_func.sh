#!/bin/bash
is_yes() {
  case "${1,,}" in
    y|yes|true) return 0 ;;
    *) return 1 ;;
  esac
}
for a in YES n True maybe; do
  if is_yes "$a"; then echo "$a: yes"; else echo "$a: no"; fi
done
