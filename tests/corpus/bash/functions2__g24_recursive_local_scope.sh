#!/bin/bash
depth_report() {
  local depth=$1
  local label="d$depth"
  if (( depth < 3 )); then
    depth_report $((depth + 1))
  fi
  echo "$label after child, depth=$depth"
}
label="top"
depth_report 0
echo "label=$label"
