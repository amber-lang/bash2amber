#!/bin/bash
# Release helper using getopts with a silent-error leading colon.

usage() {
    cat <<USAGE
Usage: $(basename "$0") [-v] [-t TAG] [-c CHANNEL] [-x] COMPONENT...
  -t TAG      release tag (default: none)
  -c CHANNEL  stable|beta|nightly (default: stable)
  -x          exclude components listed in EXCLUDE
  -v          verbose
USAGE
}

verbose=0
tag=
channel=stable
exclude_mode=0

while getopts ":vt:c:xh" opt; do
    case $opt in
        v) verbose=$((verbose + 1)) ;;
        t) tag=$OPTARG ;;
        c) channel=$OPTARG ;;
        x) exclude_mode=1 ;;
        h) usage; exit 0 ;;
        :) echo "option -$OPTARG needs an argument" >&2; exit 2 ;;
        \?) echo "unknown option -$OPTARG" >&2; usage >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))

case $channel in
    stable|beta|nightly) ;;
    *) echo "bad channel: $channel" >&2; exit 2 ;;
esac

if [ $# -eq 0 ]; then
    echo "no components given" >&2
    exit 2
fi

EXCLUDE="legacy-ui"
for comp in "$@"; do
    if [ "$exclude_mode" -eq 1 ] && [ "$comp" = "$EXCLUDE" ]; then
        [ "$verbose" -gt 0 ] && echo "skipping $comp"
        continue
    fi
    line="release $comp channel=$channel"
    [ -n "$tag" ] && line+=" tag=$tag"
    echo "$line"
    [ "$verbose" -gt 1 ] && echo "  verbose level $verbose"
done
echo "args consumed: $OPTIND"
