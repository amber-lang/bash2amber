#!/bin/bash
get() {
  case "$1" in
    ok) echo "value"; return 0 ;;
    warn) echo "partial"; return 2 ;;
    *) return 1 ;;
  esac
}
if v=$(get ok); then echo "ok:$v"; fi
if v=$(get warn); then echo "bad"; else echo "warn-branch rc=$? v=$v"; fi
v=$(get none) || echo "none-branch"
get warn; echo "direct=$?"
