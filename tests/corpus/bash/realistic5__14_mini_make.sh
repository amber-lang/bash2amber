#!/bin/bash
# A tiny make-like runner: targets with prerequisites, each built at most once
declare -A rule_deps=(
  [all]="app test"
  [app]="obj/main.o obj/util.o"
  [test]="obj/util.o"
  [obj/main.o]="src/main.c"
  [obj/util.o]="src/util.c src/util.h"
)
declare -A rule_cmd=(
  [app]="link app"
  [test]="run tests"
  [obj/main.o]="cc -c main"
  [obj/util.o]="cc -c util"
)
declare -A built=()
step=0

build() {
  local target=$1 dep needs=0
  if [[ -n ${built[$target]:-} ]]; then return 0; fi
  for dep in ${rule_deps[$target]:-}; do
    build "$dep"
    if [[ ${built[$dep]:-} -gt 0 ]]; then needs=1; fi
  done
  if [[ -z ${rule_deps[$target]:-} ]]; then
    built[$target]=1   # plain source file, treated as modified
    return 0
  fi
  if (( needs )) || [[ -z ${rule_cmd[$target]:-} ]]; then
    step=$((step + 1))
    if [[ -n ${rule_cmd[$target]:-} ]]; then
      echo "[$step] ${rule_cmd[$target]}  ($target)"
    else
      echo "[$step] phony $target"
    fi
    built[$target]=$step
  else
    built[$target]=0
  fi
}

build all
echo "steps run: $step"
echo "${!built[@]}" | tr ' ' '\n' | sort | while read -r t; do
  printf '  %-12s %s\n' "$t" "${built[$t]}"
done
