#!/bin/bash
# Cookie jar: parse Set-Cookie style lines, drop expired, serialize for a request
now=1000
declare -A jar=()
declare -A expires=()

store() {
    local line=$1
    local pair=${line%%;*}
    local name=${pair%%=*}
    local value=${pair#*=}
    local maxage=""
    if [[ $line =~ [Mm]ax-[Aa]ge=([0-9-]+) ]]; then
        maxage=${BASH_REMATCH[1]}
    fi
    if [[ -n $maxage ]]; then
        if (( maxage <= 0 )); then
            unset "jar[$name]" "expires[$name]"
            echo "deleted $name"
            return
        fi
        expires[$name]=$(( now + maxage ))
    fi
    jar[$name]=$value
    echo "stored $name"
}

expire_old() {
    local k
    for k in "${!expires[@]}"; do
        if (( expires[$k] <= now )); then
            echo "expired $k"
            unset "jar[$k]" "expires[$k]"
        fi
    done
}

store 'session=abc123; Path=/; Max-Age=60'
store 'theme=dark; Path=/'
store 'token=xyz; max-age=5'
store 'lang=en; Max-Age=0'
now=1010
expire_old

header=""
for k in $(printf '%s\n' "${!jar[@]}" | sort); do
    header+="$k=${jar[$k]}; "
done
header=${header%; }
echo "Cookie: $header"
echo "count=${#jar[@]}"
