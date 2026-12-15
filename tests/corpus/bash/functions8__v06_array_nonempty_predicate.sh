#!/bin/bash
ITEMS=()
has_items() { [ "${#ITEMS[@]}" -gt 0 ]; }
report() {
  if has_items; then
    echo "have ${#ITEMS[@]}"
  else
    echo "empty"
  fi
}
report
ITEMS+=(one two)
report
