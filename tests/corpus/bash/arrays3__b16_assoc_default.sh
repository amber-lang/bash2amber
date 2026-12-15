#!/bin/bash
declare -A hits
for ip in 10.0.0.1 10.0.0.2 10.0.0.1 10.0.0.1; do
  hits[$ip]=$(( ${hits[$ip]:-0} + 1 ))
done
for ip in 10.0.0.1 10.0.0.2 10.0.0.9; do
  echo "$ip ${hits[$ip]:-none}"
done
