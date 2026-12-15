#!/bin/bash
show() {
  echo "n=$# all=[$*]"
  printf '<%s>' "$@"; echo
}
show "a b" c
show
args=("x y" z)
show "${args[@]}"
show ${args[@]}
