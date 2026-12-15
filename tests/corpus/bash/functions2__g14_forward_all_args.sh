#!/bin/bash
target() {
  echo "count=$#"
  for a in "$@"; do echo "<$a>"; done
}
forward() {
  echo "forwarding $#"
  target "$@"
  target "x" "$@"
}
forward "a b" c "" d
