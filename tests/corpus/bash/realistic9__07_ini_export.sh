#!/usr/bin/env bash
# Parse an INI file from a heredoc and emit shell-safe assignments.

ini=$(cat <<'INI'
; global settings
name = demo app
retries = 3

[database]
host = localhost
port = 5432
password = p@ss word'with"quotes

[cache]
enabled = yes
ttl=  300
INI
)

declare -A cfg
section=global

while IFS= read -r line || [[ -n $line ]]; do
    line=${line%%;*}
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    [[ -z $line ]] && continue
    if [[ $line =~ ^\[([A-Za-z_]+)\]$ ]]; then
        section=${BASH_REMATCH[1]}
        continue
    fi
    if [[ $line =~ ^([^=]+)=(.*)$ ]]; then
        key=${BASH_REMATCH[1]}
        val=${BASH_REMATCH[2]}
        key=${key%"${key##*[![:space:]]}"}
        val=${val#"${val%%[![:space:]]*}"}
        cfg["${section}_${key// /_}"]=$val
    fi
done <<< "$ini"

for k in $(printf '%s\n' "${!cfg[@]}" | sort); do
    printf '%s=%q\n' "$k" "${cfg[$k]}"
done

eval "$(printf 'export %s=%q\n' DB_HOST "${cfg[database_host]}")"
echo "DB_HOST is now $DB_HOST"
echo "count=${#cfg[@]}"
