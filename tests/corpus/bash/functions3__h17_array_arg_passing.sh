#!/bin/bash
show_all() {
  echo "n=$#"
  for item in "$@"; do
    echo "[$item]"
  done
}
fruits=("apple pie" banana "cherry")
show_all "${fruits[@]}"
show_all "${fruits[@]:1}"
show_all ${fruits[@]}
