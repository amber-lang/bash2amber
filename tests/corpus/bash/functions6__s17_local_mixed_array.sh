#!/bin/bash
collect() {
  local -a items=(one two) && local label="set" count=${#items[@]}
  items+=("three")
  echo "$label:${#items[@]}:${items[*]}"
  echo "count=$count"
}
collect
