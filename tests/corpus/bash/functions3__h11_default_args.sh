#!/bin/bash
connect() {
  local host=${1:-localhost}
  local port=${2:-8080}
  local mode=${3:-"tcp mode"}
  echo "$host:$port ($mode)"
}
connect
connect example.org
connect "" 443
connect a b c
name=$(connect dev)
echo "[$name]"
