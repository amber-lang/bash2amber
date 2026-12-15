#!/bin/bash
# Traffic-light-ish state machine driven by an event list
STATE="idle"
TRANSITIONS=0
LOG=""

set_state() {
    local next="$1"
    LOG+="$STATE->$next "
    STATE="$next"
    TRANSITIONS=$((TRANSITIONS + 1))
}

handle_event() {
    local ev="$1"
    case "$STATE:$ev" in
        idle:start)      set_state running ;;
        running:pause)   set_state paused ;;
        paused:resume)   set_state running ;;
        running:stop|paused:stop) set_state stopped ;;
        stopped:reset)   set_state idle ;;
        *)
            echo "ignored '$ev' in state $STATE"
            return 1
            ;;
    esac
    return 0
}

run_events() {
    local ev rc=0 errors=0
    for ev in "$@"; do
        if handle_event "$ev"; then
            :
        else
            errors=$((errors + 1))
        fi
    done
    echo "errors=$errors"
    return $errors
}

EVENTS=(start pause pause resume stop reset bogus start)
run_events "${EVENTS[@]}"
rc=$?
echo "final=$STATE transitions=$TRANSITIONS rc=$rc"
echo "log: $LOG"

is_terminal() {
    [[ "$1" == stopped ]] && return 0
    return 1
}

if is_terminal "$STATE"; then
    echo "terminal"
else
    echo "not terminal"
fi

STATE=running
run_events stop
echo "after stop: $STATE"
exit "$rc"
