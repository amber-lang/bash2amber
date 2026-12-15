#!/bin/bash
# Topological sort of build dependencies (Kahn's algorithm)
declare -A DEPS
declare -A INDEG
ORDER=()
CYCLE=0

add_dep() {
    local target=$1 dep=$2
    DEPS[$target]+="$dep "
    INDEG[$target]=$(( ${INDEG[$target]:-0} + 1 ))
    INDEG[$dep]=${INDEG[$dep]:-0}
}

list_nodes() {
    local n
    for n in "${!INDEG[@]}"; do
        echo "$n"
    done | sort
}

toposort() {
    local -a queue=()
    local node dep
    declare -A remaining
    for node in $(list_nodes); do
        remaining[$node]=${INDEG[$node]}
        if [ "${remaining[$node]}" -eq 0 ]; then
            queue+=("$node")
        fi
    done
    while [ ${#queue[@]} -gt 0 ]; do
        node=${queue[0]}
        queue=("${queue[@]:1}")
        ORDER+=("$node")
        for dependent in $(list_nodes); do
            case " ${DEPS[$dependent]} " in
                *" $node "*)
                    remaining[$dependent]=$(( remaining[$dependent] - 1 ))
                    if [ "${remaining[$dependent]}" -eq 0 ]; then
                        queue+=("$dependent")
                    fi
                    ;;
            esac
        done
    done
    if [ "${#ORDER[@]}" -ne "${#INDEG[@]}" ]; then
        CYCLE=1
        return 1
    fi
    return 0
}

add_dep app lib_net
add_dep app lib_core
add_dep lib_net lib_core
add_dep lib_net util
add_dep lib_core util
add_dep tests app
add_dep docs util

if toposort; then
    echo "order: ${ORDER[*]}"
else
    echo "cycle detected"
fi

ORDER=()
add_dep util tests
if toposort; then
    echo "order2: ${ORDER[*]}"
else
    echo "cycle detected (cyc=$CYCLE)"
fi
echo "count=${#ORDER[@]}"
[ "$CYCLE" -eq 1 ] && exit 5
exit 0
