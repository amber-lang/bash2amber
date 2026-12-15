#!/usr/bin/env bash
# Escape strings for inclusion in a JSON document, one character at a time.

json_escape() {
    local s=$1 out="" c i code
    for (( i = 0; i < ${#s}; i++ )); do
        c=${s:i:1}
        case $c in
            '"') out+='\"' ;;
            '\') out+='\\' ;;
            $'\n') out+='\n' ;;
            $'\t') out+='\t' ;;
            *)
                printf -v code '%d' "'$c"
                if (( code < 32 )); then
                    printf -v c '\\u%04x' "$code"
                fi
                out+=$c
                ;;
        esac
    done
    printf '%s' "$out"
}

emit_record() {
    local name=$1 value=$2
    printf '  {"name": "%s", "value": "%s"}' "$(json_escape "$name")" "$(json_escape "$value")"
}

records=(
    'plain|simple'
    'quote"d|say "hi"'
    'back\slash|C:\temp\new'
    'tab	here|line1
line2'
)

echo "["
count=${#records[@]}
for idx in "${!records[@]}"; do
    IFS='|' read -r name value <<< "${records[idx]}"
    emit_record "$name" "$value"
    if (( idx < count - 1 )); then
        echo ","
    else
        echo
    fi
done
echo "]"
