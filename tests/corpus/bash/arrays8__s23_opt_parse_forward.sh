#!/bin/bash
show() { local a; for a in "$@"; do printf '<%s>' "$a"; done; echo; }
flags=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -v|-q) flags+=("$1") ;;
    -o) flags+=(-o "$2"); shift ;;
    --) shift; break ;;
    *) break ;;
  esac
  shift
done
show "${flags[@]}" "$@"
set -- "${flags[@]}" "$@"
echo "total=$#"
