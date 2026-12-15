#!/bin/bash
parse_csv_line() {
    local line=$1 field="" inq=0 i c next
    local -a out=()
    for (( i = 0; i < ${#line}; i++ )); do
        c=${line:i:1}
        if (( inq )); then
            if [[ $c == '"' ]]; then
                next=${line:i+1:1}
                if [[ $next == '"' ]]; then
                    field+='"'
                    (( i++ ))
                else
                    inq=0
                fi
            else
                field+=$c
            fi
        else
            case $c in
                '"') inq=1 ;;
                ,) out+=("$field"); field="" ;;
                *) field+=$c ;;
            esac
        fi
    done
    out+=("$field")
    CSV_FIELDS=("${out[@]}")
}

lineno=0
while IFS= read -r line; do
    (( lineno++ ))
    [[ -z $line || $line == \#* ]] && continue
    parse_csv_line "$line"
    printf 'row %d: %d fields\n' "$lineno" "${#CSV_FIELDS[@]}"
    idx=0
    for f in "${CSV_FIELDS[@]}"; do
        printf '  [%d]=<%s>\n' "$idx" "$f"
        (( idx++ ))
    done
done <<'CSV'
id,name,note
1,"Smith, Ann","said ""hi"""
# comment line

2,Bob,"multi word, with comma"
3,"",end
CSV
