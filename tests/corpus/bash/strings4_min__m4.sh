#!/bin/bash
f() {
  local IFS=":"
  local -a parts
  read -ra parts <<< "$1"
  for p in "${parts[@]}"; do echo "<$p>"; done
}
f "a:b:c"
