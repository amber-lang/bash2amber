#!/bin/bash
# Mini make: targets with prerequisites, run each once in dependency order
declare -A deps=(
    [all]="app docs"
    [app]="obj/main.o obj/util.o"
    [obj/main.o]="src/main.c"
    [obj/util.o]="src/util.c src/util.h"
    [docs]="README.md"
)
declare -A recipe=(
    [all]=":"
    [app]="link app"
    [obj/main.o]="compile main"
    [obj/util.o]="compile util"
    [docs]="render docs"
    [README.md]=""
)
declare -A done_set=()
visit() {
    local t=$1 d
    if [[ -n ${done_set[$t]:-} ]]; then return; fi
    done_set[$t]=visiting
    for d in ${deps[$t]:-}; do
        visit "$d"
    done
    if [[ -n ${recipe[$t]:-} && ${recipe[$t]} != ":" ]]; then
        echo "build $t <- [${deps[$t]:-}] (${recipe[$t]})"
    fi
    done_set[$t]=built
}
visit all
echo "targets built: ${#done_set[@]}"
for k in "${!done_set[@]}"; do
    [[ ${done_set[$k]} == built ]] || echo "unbuilt: $k"
done
