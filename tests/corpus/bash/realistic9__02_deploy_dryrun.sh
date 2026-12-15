#!/bin/bash
# Deploy script that prints the commands it would run unless --apply is given.
set -e

declare -A HOSTS=(
    [staging]="deploy@stg.example.test"
    [prod]="deploy@prod.example.test"
)
declare -A PORTS=([staging]=2222 [prod]=22)

APPLY=false
ENV=staging
VERSION=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --apply) APPLY=true ;;
        --env=*) ENV="${1#*=}" ;;
        --version) shift; VERSION=$1 ;;
        -*) echo "unknown option: $1" >&2; exit 2 ;;
        *) break ;;
    esac
    shift
done

if [[ -z ${HOSTS[$ENV]:-} ]]; then
    echo "error: unknown env '$ENV'" >&2
    exit 1
fi
: "${VERSION:?--version is required}"

run() {
    printf '+ %q ' "$@"; echo
    if $APPLY; then
        "$@"
    fi
}

target=${HOSTS[$ENV]}
port=${PORTS[$ENV]}
artifact="app-$VERSION.tar.gz"
remote_dir="/srv/app/releases/$VERSION"

run tar -czf "$artifact" --files-from /dev/null
run scp -P "$port" "$artifact" "$target:/tmp/$artifact"
run ssh -p "$port" "$target" "mkdir -p '$remote_dir' && tar -xzf /tmp/$artifact -C '$remote_dir'"
run ssh -p "$port" "$target" "ln -sfn '$remote_dir' /srv/app/current"

echo "env=$ENV version=$VERSION apply=$APPLY"
