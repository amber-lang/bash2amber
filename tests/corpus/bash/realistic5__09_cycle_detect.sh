#!/bin/bash
# Detect cycles in a package dependency graph (DFS with colors)
declare -A deps=(
  [app]="core ui"
  [core]="util"
  [ui]="core render"
  [render]="util"
  [util]=""
  [plugin]="app"
  [loopA]="loopB"
  [loopB]="loopC"
  [loopC]="loopA"
)

declare -A color=()   # unset=white, 1=grey(in stack), 2=black(done)
declare -a stack=()
cycles=0

visit() {
  local node=$1 dep
  color[$node]=1
  stack+=("$node")
  for dep in ${deps[$node]}; do
    case ${color[$dep]:-0} in
      0) visit "$dep" ;;
      1)
        local path="" started=0 n
        for n in "${stack[@]}"; do
          [[ $n == "$dep" ]] && started=1
          (( started )) && path+="$n -> "
        done
        echo "cycle: ${path}$dep"
        ((cycles++))
        ;;
    esac
  done
  unset 'stack[${#stack[@]}-1]'
  color[$node]=2
}

for node in $(printf '%s\n' "${!deps[@]}" | sort); do
  [[ ${color[$node]:-0} == 0 ]] && visit "$node"
done
echo "cycles found: $cycles"
