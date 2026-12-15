#!/bin/bash
parse() {
  local cmd=${1:-help}
  shift 2>/dev/null || true
  echo "cmd=$cmd rest=$#"
  echo "rest=${*:-none}"
}
parse
parse run a b
