#!/bin/bash
# Inventory system with associative arrays
declare -A STOCK PRICE CATEGORY
declare -A LOW_STOCK_WARN
THRESHOLD=5
EVENTS_APPLIED=0

add_item() {
    local sku="$1" name="$2" qty="$3" price="$4" cat="${5:-misc}"
    if [[ -n ${STOCK[$sku]} ]]; then
        echo "duplicate sku $sku" >&2
        return 1
    fi
    STOCK[$sku]=$qty
    PRICE[$sku]=$price
    CATEGORY[$sku]=$cat
    NAMES[$sku]=$name
    EVENTS_APPLIED=$((EVENTS_APPLIED + 1))
}
declare -A NAMES

remove_stock() {
    local sku=$1 n=$2
    local have=${STOCK[$sku]:-}
    if [ -z "$have" ]; then
        return 4
    fi
    if (( have < n )); then
        return 5
    fi
    STOCK[$sku]=$(( have - n ))
    if (( STOCK[$sku] < THRESHOLD )); then
        LOW_STOCK_WARN[$sku]=1
    fi
    EVENTS_APPLIED=$((EVENTS_APPLIED + 1))
    return 0
}

restock() {
    local sku=$1 n=$2
    [[ -v STOCK[$sku] ]] || return 4
    STOCK[$sku]=$(( STOCK[$sku] + n ))
    unset 'LOW_STOCK_WARN[$sku]'
    EVENTS_APPLIED=$((EVENTS_APPLIED + 1))
}

value_of() {
    local sku total=0
    for sku in "$@"; do
        total=$(( total + STOCK[$sku] * PRICE[$sku] ))
    done
    echo "$total"
}

by_category() {
    local cat=$1 sku
    local -a members=()
    for sku in "${!CATEGORY[@]}"; do
        if [ "${CATEGORY[$sku]}" = "$cat" ]; then
            members+=("$sku")
        fi
    done
    echo "${#members[@]} item(s) in $cat"
}

add_item A100 "Widget" 10 3 tools
add_item B200 "Gadget" 4 25 toys
add_item C300 "Doohickey" 20 1
add_item A100 "Dup" 1 1
echo "dup rc=$?"

remove_stock A100 7; echo "rc=$? A100 now ${STOCK[A100]}"
remove_stock B200 9; echo "rc=$? (insufficient)"
remove_stock Z999 1; echo "rc=$? (unknown)"
restock B200 10; echo "rc=$? B200 now ${STOCK[B200]}"
remove_stock A100 1; echo "rc=$?"

echo "value: $(value_of A100 B200 C300)"
by_category tools
by_category misc

echo "low stock: ${!LOW_STOCK_WARN[*]}"
for sku in $(printf '%s\n' "${!STOCK[@]}" | sort); do
    printf '%-6s %-10s qty=%3d price=%5.2f\n' "$sku" "${NAMES[$sku]}" "${STOCK[$sku]}" "${PRICE[$sku]}"
done
echo "events=$EVENTS_APPLIED"
[ ${#LOW_STOCK_WARN[@]} -eq 0 ] && exit 0
exit 3
