#!/bin/bash
gen() {
  local rows=$1
  cat <<CSV
$(for i in $(seq 1 "$rows"); do echo "$i"; done)
CSV
}
gen 3
