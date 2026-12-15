#!/bin/bash
# Ledger with validation and error codes
E_OK=0 E_FORMAT=10 E_AMOUNT=11 E_ACCOUNT=12 E_BALANCE=13
declare -A balance=()
line_no=0
last_err=$E_OK

validate() {
    local acct=$1 amt=$2
    if [[ ! $acct =~ ^[A-Z]{2}[0-9]{3}$ ]]; then
        return $E_ACCOUNT
    fi
    if [[ ! $amt =~ ^[+-]?[0-9]+$ ]]; then
        return $E_AMOUNT
    fi
    return $E_OK
}

post() {
    local acct=$1 amt=$2
    validate "$acct" "$amt"
    local rc=$?
    if [ $rc -ne 0 ]; then
        return $rc
    fi
    local cur=${balance[$acct]:-0}
    local new=$((cur + amt))
    if (( new < 0 )); then
        return $E_BALANCE
    fi
    balance[$acct]=$new
    return 0
}

ledger=$(cat <<'L'
AB123 +500
AB123 -200
XY999 +50
AB1234 +10
CD456 abc
CD456 +75
CD456 -100
AB123 -400
CD456 -75
L
)

while read -r acct amt; do
    line_no=$((line_no + 1))
    if [ -z "$acct" ] || [ -z "$amt" ]; then
        echo "line $line_no: E_FORMAT"
        last_err=$E_FORMAT
        continue
    fi
    if post "$acct" "$amt"; then
        echo "line $line_no: ok $acct $amt"
    else
        rc=$?
        last_err=$rc
        case $rc in
            11) label=bad-amount ;;
            12) label=bad-account ;;
            13) label=overdraft ;;
            *)  label=unknown ;;
        esac
        echo "line $line_no: error $rc ($label)"
    fi
done <<< "$ledger"

for k in $(printf '%s\n' "${!balance[@]}" | sort); do
    echo "$k=${balance[$k]}"
done
exit $last_err
