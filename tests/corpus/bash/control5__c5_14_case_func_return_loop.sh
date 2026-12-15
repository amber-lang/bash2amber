#!/bin/bash
probe() {
  for f in "$@"; do
    case $f in
      *.log|*.txt)
        return 3 ;;
      -h|--help|-?)
        echo "help-for $f"
        ;;
      *)
        echo "skip $f"
        ;;
    esac
  done
  return 0
}
probe -h x; echo "r=$?"
probe a -? b; echo "r=$?"
probe a b.log c; echo "r=$?"
probe a b || echo "or-path $?"
