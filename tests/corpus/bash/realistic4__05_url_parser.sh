#!/bin/bash
# Split a URL into components with parameter expansion
parse_url() {
    local url=$1
    local scheme userinfo hostport host port path query fragment
    scheme=${url%%://*}
    local rest=${url#*://}
    fragment=""
    if [[ $rest == *'#'* ]]; then
        fragment=${rest#*#}
        rest=${rest%%#*}
    fi
    query=""
    if [[ $rest == *\?* ]]; then
        query=${rest#*\?}
        rest=${rest%%\?*}
    fi
    hostport=${rest%%/*}
    path=/${rest#*/}
    [[ $rest == */* ]] || path=/
    userinfo=""
    if [[ $hostport == *@* ]]; then
        userinfo=${hostport%@*}
        hostport=${hostport##*@}
    fi
    host=${hostport%%:*}
    port=""
    if [[ $hostport == *:* ]]; then
        port=${hostport##*:}
    fi
    printf 'scheme=%s\nuser=%s\nhost=%s\nport=%s\npath=%s\n' "$scheme" "${userinfo:-<none>}" "$host" "${port:-default}" "$path"
    if [ -n "$query" ]; then
        local IFS='&' pair
        for pair in $query; do
            printf '  param %s -> %s\n' "${pair%%=*}" "${pair#*=}"
        done
    fi
    echo "  fragment=${fragment:-<none>}"
}

parse_url "https://alice:secret@example.com:8443/api/v1/items?page=2&sort=name#top"
parse_url "http://localhost/index.html"
parse_url "ftp://files.example.org:21"
