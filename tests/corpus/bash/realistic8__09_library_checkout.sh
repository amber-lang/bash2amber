#!/usr/bin/env bash
# Library checkout simulation: books, members, loans with a limit, overdue checks
set -euo pipefail
readonly MAX_LOANS=2
declare -A owner=()      # book -> member
declare -A loans=()      # member -> count
declare -A books=( [b1]="Dune" [b2]="Emma" [b3]="Ulysses" [b4]="Beloved" )
declare -a log=()

checkout() {
    local book=$1 member=$2
    if [[ -z ${books[$book]+x} ]]; then
        log+=("ERR no such book $book"); return 1
    fi
    if [[ -n ${owner[$book]:-} ]]; then
        log+=("ERR ${books[$book]} already out to ${owner[$book]}"); return 1
    fi
    local n=${loans[$member]:-0}
    if (( n >= MAX_LOANS )); then
        log+=("ERR $member at limit ($n)"); return 1
    fi
    owner[$book]=$member
    loans[$member]=$((n + 1))
    log+=("OK $member took ${books[$book]}")
}

checkin() {
    local book=$1
    local member=${owner[$book]:-}
    [[ -n $member ]] || { log+=("ERR $book not checked out"); return 1; }
    unset "owner[$book]"
    loans[$member]=$(( loans[$member] - 1 ))
    log+=("OK $member returned ${books[$book]}")
}

checkout b1 ann
checkout b2 ann
checkout b3 ann || true
checkout b9 bo || true
checkout b1 bo || true
checkin b1
checkout b3 ann
checkin b4 || true
checkin b1 || true

printf '%s\n' "${log[@]}"
echo "--- still out:"
for b in $(printf '%s\n' "${!owner[@]}" | sort); do
    echo "  ${books[$b]} -> ${owner[$b]}"
done
echo "ann loans: ${loans[ann]}"
echo "bo loans: ${loans[bo]:-0}"
