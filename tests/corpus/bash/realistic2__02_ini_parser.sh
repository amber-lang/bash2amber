#!/bin/bash
# INI parser with sections, storing values in an associative array
declare -A CONF
SECTIONS=()

trim() {
    local s="$1"
    s="${s#"${s%%[![:space:]]*}"}"
    s="${s%"${s##*[![:space:]]}"}"
    printf '%s' "$s"
}

parse_ini() {
    local current=""
    local line key value
    local lineno=0
    while IFS= read -r line; do
        lineno=$((lineno + 1))
        line=$(trim "$line")
        case "$line" in
            ""|\#*|\;*) continue ;;
            \[*\])
                current="${line#[}"
                current="${current%]}"
                SECTIONS+=("$current")
                ;;
            *=*)
                if [ -z "$current" ]; then
                    echo "line $lineno: key outside section" >&2
                    return 3
                fi
                key="$(trim "${line%%=*}")"
                value="$(trim "${line#*=}")"
                CONF["$current.$key"]="$value"
                ;;
            *)
                echo "line $lineno: syntax error: $line" >&2
                return 4
                ;;
        esac
    done
}

get_val() {
    local k="$1"
    local default="$2"
    if [[ -v CONF[$k] ]]; then
        echo "${CONF[$k]}"
    else
        echo "$default"
    fi
}

parse_ini <<'INI'
; global comment
[server]
host = example.local
port = 8080
  debug=  true  

# another comment
[paths]
root = /srv/www
logs=/var/log/app
[empty]
INI
status=$?
echo "parse status: $status"
echo "sections: ${SECTIONS[*]}"
echo "host=$(get_val server.host none)"
echo "port=$(get_val server.port none)"
echo "debug=$(get_val server.debug none)"
echo "logs=$(get_val paths.logs none)"
echo "missing=$(get_val server.missing fallback)"

for k in "${!CONF[@]}"; do
    echo "$k"
done | sort

parse_ini <<'INI'
[ok]
a = 1
orphan line without equals
INI
echo "second status: $?"

parse_ini <<'INI'
k = v
INI
echo "third status: $?"
