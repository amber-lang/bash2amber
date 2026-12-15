#!/bin/bash
# Validate environment before running a job; fill in defaults with := and :-.

: "${JOB_NAME:=nightly}"
: "${JOB_RETRIES:=2}"
export JOB_NAME JOB_RETRIES

require_cmd() {
    local c
    for c in "$@"; do
        if [[ -z $(type -P "$c") ]]; then
            echo "missing required command: $c"
            return 1
        fi
    done
    return 0
}

if ! require_cmd sh printf definitely_not_a_real_tool_xyz; then
    echo "requirements not met"
fi

require_cmd sh cat && echo "basic tools present"

mode=${1:-}
label=${mode:+mode-$mode}
label=${label:-default-mode}
echo "label=$label job=$JOB_NAME retries=$JOB_RETRIES"

if [[ -n ${OPTIONAL_TOKEN+x} ]]; then
    echo "token set (${#OPTIONAL_TOKEN} chars)"
else
    echo "no token"
fi

unset JOB_RETRIES
echo "after unset: retries=${JOB_RETRIES:-fallback}"

: "${JOB_RETRIES:?JOB_RETRIES is required}" 2>/dev/null
echo "status after gated expansion: $?"
