#!/bin/bash
declare -A cfg=([host]=localhost [port]=8080 [empty]=)
for k in host port empty missing; do
  if [[ -v cfg[$k] ]]; then echo "$k set: '${cfg[$k]}'"; else echo "$k unset"; fi
done
