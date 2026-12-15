#!/bin/bash
greet() {
  local who=${1:-world}
  local greeting=${2:-Hello}
  echo "$greeting, $who"
}
greet
greet Ann
greet Bo Hi
need() {
  echo "first=${1:?first arg required}"
}
need yes
echo "done"
