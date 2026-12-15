#!/bin/bash
# Lint crontab-like entries: field count, ranges, and command presence
lint_line() {
    local lineno=$1 line=$2
    local -a f
    read -r -a f <<< "$line"
    if (( ${#f[@]} < 6 )); then
        echo "line $lineno: expected >=6 fields, got ${#f[@]}"
        return 1
    fi
    local names=(minute hour dom month dow)
    local limits=(59 23 31 12 7)
    local i v
    for i in 0 1 2 3 4; do
        v=${f[i]}
        if [[ $v == "*" ]]; then continue; fi
        if [[ $v =~ ^[0-9]+$ ]]; then
            if (( 10#$v > ${limits[i]} )); then
                echo "line $lineno: ${names[i]} out of range: $v"
                return 1
            fi
        elif [[ $v =~ ^\*/[0-9]+$ || $v =~ ^[0-9]+-[0-9]+$ || $v =~ ^[0-9,]+$ ]]; then
            :
        else
            echo "line $lineno: bad ${names[i]} field '$v'"
            return 1
        fi
    done
    local cmd="${f[*]:5}"
    local prog=${cmd%% *}
    if [[ $prog == /* ]]; then
        echo "line $lineno: ok (absolute: $prog)"
    else
        echo "line $lineno: ok (relative: $prog)"
    fi
}

crontab_text='# nightly jobs
0 3 * * * /usr/bin/backup --full
*/15 * * * * /usr/local/bin/poll
61 2 * * * /bin/true
30 4 1-5 * 1 cleanup.sh
5 6 * *
0,30 9-17 * * 1-5 /opt/report
x 1 * * * /bin/oops'

lineno=0
errors=0
while IFS= read -r line; do
    lineno=$((lineno + 1))
    [[ -z $line || $line == '#'* ]] && continue
    lint_line "$lineno" "$line" || errors=$((errors + 1))
done <<< "$crontab_text"
echo "errors: $errors"
