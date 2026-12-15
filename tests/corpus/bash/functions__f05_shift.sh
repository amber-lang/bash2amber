#!/bin/bash
consume() {
  while [ $# -gt 0 ]; do
    echo "arg: $1"
    shift
  done
  echo "left: $#"
}
consume one two three
