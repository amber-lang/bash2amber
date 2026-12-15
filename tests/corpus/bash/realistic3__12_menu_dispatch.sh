#!/bin/bash
# command dispatch table with indirection
declare -A handlers=( [add]=do_add [show]=do_show [clear]=do_clear )
items=()
do_add()   { items+=("$*"); echo "added: $*"; }
do_show()  { local i=1; for it in "${items[@]}"; do echo "$((i++)). $it"; done; }
do_clear() { items=(); echo "cleared"; }
dispatch() {
    local cmd=$1; shift
    local fn=${handlers[$cmd]:-}
    if [[ -z $fn ]]; then
        echo "unknown command: $cmd" >&2
        return 1
    fi
    "$fn" "$@"
}
commands=(
    "add milk"
    "add bread and eggs"
    "show"
    "frobnicate"
    "clear"
    "show"
)
errors=0
for line in "${commands[@]}"; do
    read -ra parts <<< "$line"
    dispatch "${parts[@]}" || ((errors++))
done
echo "errors=$errors items=${#items[@]}"
case "${items[*]:-none}" in
    none) echo "empty list" ;;&
    *) echo "non-empty" ;;
esac
