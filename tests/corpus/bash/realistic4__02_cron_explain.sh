#!/bin/bash
# Explain a 5-field cron expression in plain words
name_month=(x January February March April May June July August September October November December)
name_day=(Sunday Monday Tuesday Wednesday Thursday Friday Saturday)

describe_field() {
    local value=$1 label=$2 min=$3 max=$4
    case $value in
        '*') echo "every $label" ;;
        */*)
            local step=${value#*/}
            echo "every $step ${label}s" ;;
        *-*)
            local lo=${value%-*} hi=${value#*-}
            echo "$label $lo through $hi" ;;
        *,*)
            echo "$label in {${value//,/, }}" ;;
        *)
            if (( value < min || value > max )); then
                echo "INVALID $label: $value"
                return 1
            fi
            echo "$label $value" ;;
    esac
}

explain() {
    local expr="$1"
    local -a f
    read -r -a f <<< "$expr"
    if [ "${#f[@]}" -ne 5 ]; then
        echo "error: expected 5 fields, got ${#f[@]}"
        return 1
    fi
    local minute=${f[0]} hour=${f[1]} dom=${f[2]} month=${f[3]} dow=${f[4]}
    local out="at minute $(describe_field "$minute" minute 0 59)"
    out+=", hour: $(describe_field "$hour" hour 0 23)"
    if [[ $month != '*' ]]; then
        out+=", months: ${name_month[${month%%-*}]:-$month}"
    fi
    if [[ $dow == [0-6] ]]; then
        out+=" on ${name_day[$dow]}"
    fi
    echo "$out"
}

for e in "30 9 * * 1" "*/15 * * * *" "0 0-5 1,15 * *" "0 12 * 3 *" "5 * * * 6" "70 1 * * *" "1 2 3"; do
    printf '%-18s => ' "$e"
    explain "$e" || echo "  (rejected)"
done
