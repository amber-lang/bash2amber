#!/bin/bash
# Bank account simulation with validation returning status codes
declare -A BALANCE
declare -A OWNER
LEDGER_COUNT=0
readonly OK=0 E_NOACCT=10 E_FUNDS=11 E_AMOUNT=12 E_EXISTS=13

validate_amount() {
    local amt="$1"
    if [[ ! "$amt" =~ ^[0-9]+$ ]]; then
        return $E_AMOUNT
    fi
    if (( amt <= 0 )); then
        return $E_AMOUNT
    fi
    return $OK
}

account_exists() {
    [[ -n "${BALANCE[$1]+set}" ]]
}

open_account() {
    local id=$1 owner=$2
    if account_exists "$id"; then
        return $E_EXISTS
    fi
    BALANCE[$id]=0
    OWNER[$id]=$owner
    return $OK
}

deposit() {
    local id=$1 amt=$2
    account_exists "$id" || return $E_NOACCT
    validate_amount "$amt" || return $?
    BALANCE[$id]=$(( BALANCE[$id] + amt ))
    LEDGER_COUNT=$((LEDGER_COUNT + 1))
    return $OK
}

withdraw() {
    local id=$1 amt=$2
    account_exists "$id" || return $E_NOACCT
    validate_amount "$amt" || return $?
    if (( BALANCE[$id] < amt )); then
        return $E_FUNDS
    fi
    BALANCE[$id]=$(( BALANCE[$id] - amt ))
    LEDGER_COUNT=$((LEDGER_COUNT + 1))
}

transfer() {
    local from=$1 to=$2 amt=$3
    withdraw "$from" "$amt" || { echo "transfer aborted: $?"; return $?; }
    deposit "$to" "$amt" || {
        local rc=$?
        deposit "$from" "$amt"
        echo "rolled back ($rc)"
        return $rc
    }
    return 0
}

report() {
    local id
    for id in alice bob carol; do
        if account_exists "$id"; then
            printf '%-6s %-8s %6d\n' "$id" "${OWNER[$id]}" "${BALANCE[$id]}"
        fi
    done
}

open_account alice Smith
open_account bob Jones
open_account alice Dup
echo "dup status: $?"
deposit alice 500; echo "deposit: $?"
deposit alice -5; echo "neg deposit: $?"
deposit alice abc; echo "text deposit: $?"
withdraw bob 10; echo "overdraw: $?"
transfer alice bob 120; echo "transfer: $?"
transfer alice dave 10; echo "to unknown: $?"
report
echo "ledger=$LEDGER_COUNT"
withdraw carol 1; s=$?
echo "carol status: $s"
[ $s -eq $E_NOACCT ] && exit 0
exit 1
