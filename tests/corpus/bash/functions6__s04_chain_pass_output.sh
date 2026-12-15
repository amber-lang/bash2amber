#!/bin/bash
double() { echo $(( $1 * 2 )); }
addone() { echo $(( $1 + 1 )); }
pipeline() {
  local v
  v=$(double "$1")
  v=$(addone "$v")
  echo "final: $v"
}
pipeline 5
pipeline 10
