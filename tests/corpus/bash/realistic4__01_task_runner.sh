#!/bin/bash
# Makefile-like task runner: targets with dependencies, run each once
declare -A deps=(
    [all]="build test"
    [build]="gen compile"
    [gen]=""
    [compile]="gen"
    [test]="build"
    [clean]=""
)
declare -A recipe=(
    [gen]="echo generating sources"
    [compile]="echo compiling objects"
    [build]="echo linking binary"
    [test]="echo running tests"
    [clean]="echo cleaning"
    [all]=""
)
declare -A done_set
order=()

visit() {
    local target=$1 depth=${2:-0}
    if [[ -n ${done_set[$target]:-} ]]; then
        return 0
    fi
    if [[ -z ${deps[$target]+x} ]]; then
        echo "no rule to make target '$target'" >&2
        return 2
    fi
    local d
    for d in ${deps[$target]}; do
        visit "$d" $((depth + 1)) || return $?
    done
    done_set[$target]=1
    order+=("$target")
    printf '%*s[%s]\n' "$((depth * 2))" '' "$target"
    if [ -n "${recipe[$target]}" ]; then
        eval "${recipe[$target]}"
    fi
}

visit all
echo "order: ${order[*]}"
echo "count: ${#order[@]}"
visit clean
echo "after clean: ${#order[@]}"
done_set=()
order=()
visit nosuch
echo "rc=$?"
