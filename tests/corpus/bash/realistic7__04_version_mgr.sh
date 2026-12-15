#!/bin/bash
# Mini version manager: install fake versions, switch the "current" symlink, prune
ROOT=$(mktemp -d)
trap 'rm -rf "$ROOT"' EXIT
cd "$ROOT" || exit 1
mkdir -p versions bin

install_version() {
    local v=$1
    if [[ -d versions/$v ]]; then
        echo "already installed: $v"
        return 0
    fi
    mkdir -p "versions/$v/bin"
    printf '#!/bin/sh\necho tool %s\n' "$v" > "versions/$v/bin/tool"
    chmod +x "versions/$v/bin/tool"
    echo "installed $v"
}

use_version() {
    local v=$1
    [[ -d versions/$v ]] || { echo "no such version: $v" >&2; return 1; }
    ln -sfn "../versions/$v" current
    echo "now using $v"
}

list_versions() {
    local d
    for d in versions/*/; do
        d=${d%/}; d=${d#versions/}
        if [[ -L current && $(readlink current) == "../versions/$d" ]]; then
            echo "* $d"
        else
            echo "  $d"
        fi
    done
}

prune() {
    local keep=$1 dirs=() i
    mapfile -t dirs < <(ls versions | sort -V)
    local total=${#dirs[@]}
    for (( i = 0; i < total - keep; i++ )); do
        rm -rf "versions/${dirs[i]}"
        echo "pruned ${dirs[i]}"
    done
}

install_version 1.2.0
install_version 1.10.0
install_version 1.9.3
install_version 2.0.0
install_version 1.2.0
use_version 1.10.0
use_version 9.9.9 || echo "failed as expected"
list_versions
prune 2
list_versions
if [[ -L current ]]; then
    ./current/bin/tool
    echo "link target: $(readlink current)"
fi
