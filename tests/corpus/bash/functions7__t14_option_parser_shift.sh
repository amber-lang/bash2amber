#!/bin/bash
parse() {
  verbose=0; out=""; rest=()
  while [[ $# -gt 0 ]]; do
    case $1 in
      -v|--verbose) verbose=1; shift ;;
      -o) out=$2; shift 2 ;;
      --) shift; rest+=("$@"); break ;;
      -*) echo "unknown: $1"; return 2 ;;
      *) rest+=("$1"); shift ;;
    esac
  done
}
parse -v -o file.txt one -- -two three
echo "verbose=$verbose out=$out rest=${rest[*]}"
parse -x; echo "status=$?"
