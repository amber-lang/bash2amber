#!/bin/bash
declare -A m=([a]=1 [b]=2 [c]=3)
for k in "${!m[@]}"; do
  if [ "${m[$k]}" -gt 1 ]; then unset "m[$k]"; fi
done
printf '%s\n' "${!m[@]}" | sort
