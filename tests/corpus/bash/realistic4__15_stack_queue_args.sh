#!/bin/bash
# Argument-list manipulation: queue of jobs using set -- and shift
queue() { set -- "$@" "$1"; }

jobs=()
add_job() { jobs+=("$1"); }

add_job "compress logs"
add_job "upload 'big file.tar'"
add_job "notify \"ops team\""
add_job 'cleanup $HOME/tmp'

processed=0
while [ ${#jobs[@]} -gt 0 ]; do
    job=${jobs[0]}
    jobs=("${jobs[@]:1}")
    set -- $job
    cmd=$1
    shift
    processed=$((processed + 1))
    printf 'job %d: cmd=%s args=%d\n' "$processed" "$cmd" "$#"
    case $cmd in
        upload) printf '  upload target: %s\n' "$*" ;;
        notify) printf '  notify: [%s]\n' "$*" ;;
        *) printf '  generic: %q\n' "$job" ;;
    esac
done

set -- alpha beta gamma delta
echo "before: $# args, first=$1"
shift 2
echo "after shift 2: $*"
set -- "${@:2}" tail
echo "rebuilt: $# => $*"
printf '%s|' "$@"; echo
