#!/bin/bash
connect() {
  local host=${1:-localhost}
  local port=${2:-8080}
  shift 2 2>/dev/null || shift $#
  echo "host=$host port=$port extra=$#:$*"
}
connect
connect example.org
connect example.org 443 x y z
connect a b
