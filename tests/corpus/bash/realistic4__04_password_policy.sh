#!/bin/bash
# Password policy checker, prints failure codes
check_password() {
    local pw="$1" errors=0 codes=""
    if [ ${#pw} -lt 8 ]; then
        codes+="L1 "; errors=$((errors + 1))
    fi
    if ! [[ $pw =~ [A-Z] ]]; then
        codes+="U1 "; ((errors++))
    fi
    if ! [[ $pw =~ [0-9] ]]; then
        codes+="D1 "; ((errors++))
    fi
    if ! [[ $pw =~ [^[:alnum:]] ]]; then
        codes+="S1 "; ((errors++))
    fi
    if [[ $pw == *password* || $pw == *123* ]]; then
        codes+="W1 "; ((errors++))
    fi
    local stripped=${pw//[^a-z]/}
    if [ "${#stripped}" -lt 2 ]; then
        codes+="A2 "; ((errors++))
    fi
    if [ $errors -eq 0 ]; then
        echo "OK"
    else
        echo "FAIL($errors): ${codes% }"
    fi
    return $errors
}

passwords=("Tr0ub4dor&3" "short" "alllowercase1!" "NoDigits!!" "Password123!" "Xk9#mQ2wZ" "ab")
pass=0
for p in "${passwords[@]}"; do
    res=$(check_password "$p")
    rc=$?
    printf '%-16s %s (rc=%d)\n' "$p" "$res" "$rc"
    [ "$rc" -eq 0 ] && pass=$((pass + 1))
done
echo "passed $pass of ${#passwords[@]}"
