#!/bin/bash
f() {
  local IFS=":"
  local p
  for p in $1; do echo "<$p>"; done
}
f "a:b:c"
