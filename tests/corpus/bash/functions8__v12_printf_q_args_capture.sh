#!/bin/bash
quote_all() {
  printf '%q ' "$@"
}
line=$(quote_all "a b" 'c$d' "e'f")
echo "[$line]"
eval "set -- $line"
echo "count=$#"
echo "2nd=$2"
