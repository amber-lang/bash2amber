#!/bin/bash
# Layered configuration: defaults < file < environment
APP_HOST=localhost
APP_PORT=8080
APP_DEBUG=
APP_TAGS=()

apply_file() {
    local line key val
    while IFS='=' read -r key val; do
        case $key in
            host) APP_HOST=$val ;;
            port) APP_PORT=$val ;;
            debug) APP_DEBUG=$val ;;
            tag) APP_TAGS+=("$val") ;;
            *) echo "ignored key '$key'" ;;
        esac
    done
}

apply_file <<'CFG'
host=example.org
tag=alpha
tag=beta
verbose=1
CFG

: "${APP_PORT:=9000}"
: "${APP_LOG:=/var/log/app.log}"
echo "host=$APP_HOST port=$APP_PORT log=$APP_LOG"
echo "debug=${APP_DEBUG:+on}${APP_DEBUG:-off}"
echo "tags=${#APP_TAGS[@]} first=${APP_TAGS[0]:-none} last=${APP_TAGS[-1]}"

FOO=1
unset BAR
echo "foo-set=${FOO:+yes} bar-set=${BAR:+yes} bar-default=${BAR-unset}"
for t in "${APP_TAGS[@]}"; do
    printf 'tag:%s ' "$t"
done
echo
if [[ -z ${APP_DEBUG} ]]; then
    echo "debug disabled"
fi
