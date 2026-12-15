#!/bin/bash
info() {
  echo "n=$# first=$1 last=${!#}"
  echo "joined=$*"
}
info "a b" c "d e f"
