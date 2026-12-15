#!/usr/bin/env bash
# key = value config with comments, sections, quoting
declare -A cfg
section=""
config_text='
# global settings
name = "demo app"
debug=false   # inline comment
[server]
host = localhost
port=8080
  timeout =  30
[paths]
root=/var/www
logs = ${root}/logs
'
while IFS= read -r line; do
    line="${line%%#*}"
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z $line ]] && continue
    if [[ $line =~ ^\[([a-z]+)\]$ ]]; then
        section=${BASH_REMATCH[1]}
        continue
    fi
    if [[ $line == *=* ]]; then
        key=${line%%=*}
        val=${line#*=}
        key=${key%"${key##*[! ]}"}
        val=${val# }
        val=${val//\"/}
        [[ -n $section ]] && key="$section.$key"
        cfg[$key]=$val
    fi
done <<< "$config_text"

for k in $(printf '%s\n' "${!cfg[@]}" | sort); do
    printf '%-14s => [%s]\n' "$k" "${cfg[$k]}"
done
echo "count=${#cfg[@]}"
port=${cfg[server.port]:-9999}
echo "port+1=$((port + 1))"
echo "missing=${cfg[nope]:-default}"
