#!/bin/bash
report() {
  local name=$1
  printf 'report for %s\n' "$name"
  printf 'status: %s\n' ok
}
report alpha > r1.txt
report beta >> r1.txt
wc -l < r1.txt
sed -n '2p' r1.txt
