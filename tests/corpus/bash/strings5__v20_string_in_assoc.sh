#!/bin/bash
declare -A env
env[path with spaces]="/usr/bin:/bin"
env['key*']='star $x'
for k in "${!env[@]}"; do
  printf '%s => %s\n' "$k" "${env[$k]}" | sort
done | sort
echo "${env[key*]}"
