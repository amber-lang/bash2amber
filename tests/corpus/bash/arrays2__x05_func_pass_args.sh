#!/bin/bash
show_all() {
  local count=$#
  echo "got $count args"
  for a in "$@"; do
    echo "arg: $a"
  done
}
words=(one "two three" four)
show_all "${words[@]}"
show_all "${words[*]}"
