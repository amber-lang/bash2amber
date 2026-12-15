#!/bin/bash
# Turn flat key=value lines into a pretty JSON object
json_escape() {
    local s=$1
    s=${s//\\/\\\\}
    s=${s//\"/\\\"}
    s=${s//$'\t'/\\t}
    printf '%s' "$s"
}

is_number() {
    [[ $1 =~ ^-?[0-9]+(\.[0-9]+)?$ ]]
}

input=$(cat <<'DATA'
name = "widget"
count=42
ratio = 0.75
path=C:\tmp\new
note = hello "quoted" world
enabled=true
DATA
)

echo "{"
total=0
while IFS= read -r line; do
    [[ -z $line || $line == \#* ]] && continue
    key=${line%%=*}
    val=${line#*=}
    key=${key//[[:space:]]/}
    val=${val#"${val%%[![:space:]]*}"}
    val=${val%"${val##*[![:space:]]}"}
    total=$((total + 1))
    if is_number "$val"; then
        out=$val
    elif [[ $val == true || $val == false ]]; then
        out=$val
    else
        val=${val#\"}
        val=${val%\"}
        out="\"$(json_escape "$val")\""
    fi
    printf '  "%s": %s,\n' "$key" "$out"
done <<< "$input"
echo "  \"_count\": $total"
echo "}"
