#!/bin/bash
check() {
  local v="$1"
  if [[ "$v" == "10" ]]; then echo "str-ten"; fi
  if [ "$v" -eq 10 ] 2>/dev/null; then echo "num-ten"; fi
  if [[ "$v" > "9" ]]; then echo "gt9-lex"; else echo "le9-lex"; fi
  if (( v > 9 )); then echo "gt9-num"; fi
}
check 10
check 9
