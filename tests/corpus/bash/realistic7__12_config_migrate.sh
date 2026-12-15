#!/bin/bash
# Migrate an old key=value config to a new layout: rename keys, drop deprecated, add defaults
cfg=$(mktemp)
trap 'rm -f "$cfg"' EXIT
cat > "$cfg" <<'OLD'
# legacy config
server_host = example.internal
server_port=8080
debug_mode = yes
log_dir=/var/log/app
timeout_secs = 30
; deprecated section
old_cache_size=512
OLD

declare -A renames=( [server_host]=host [server_port]=port [log_dir]=logging.dir [timeout_secs]=timeout )
declare -a dropped=()
declare -A out=()

while IFS= read -r raw; do
    line=${raw%%#*}
    line=${line%%;*}
    line=$(echo "$line" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
    [[ -z $line ]] && continue
    key=${line%%=*}
    val=${line#*=}
    key=${key// /}; val=${val# }
    case $key in
        debug_mode)
            case $val in
                yes|true|1) val=on ;;
                *)          val=off ;;
            esac
            key=debug ;;
        old_*) dropped+=("$key"); continue ;;
    esac
    new=${renames[$key]:-$key}
    out[$new]=$val
done < "$cfg"

out[version]=2
out[timeout]=${out[timeout]:-60}

for k in $(printf '%s\n' "${!out[@]}" | sort); do
    printf '%s = %s\n' "$k" "${out[$k]}"
done
echo "dropped: ${dropped[*]}"
