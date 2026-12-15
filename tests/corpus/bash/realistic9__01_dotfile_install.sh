#!/usr/bin/env bash
# Install dotfiles into a fake HOME by symlinking, backing up existing files.
set -u

DRY_RUN=0
usage() { echo "usage: $0 [-n] [-h HOME]" >&2; exit 2; }

while getopts ":nh:" opt; do
    case $opt in
        n) DRY_RUN=1 ;;
        h) TARGET_HOME=$OPTARG ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))

TARGET_HOME=${TARGET_HOME:-$(mktemp -d)}
trap 'rm -rf "$REPO" "$TARGET_HOME"' EXIT
REPO=$(mktemp -d)

FILES=(bashrc gitconfig vimrc "config/nvim/init.lua")
for f in "${FILES[@]}"; do
    mkdir -p "$REPO/$(dirname "$f")"
    printf '# %s\n' "$f" > "$REPO/$f"
done

# Pre-existing file in the target home gets backed up.
mkdir -p "$TARGET_HOME/config/nvim"
echo "old vimrc" > "$TARGET_HOME/vimrc"

link_one() {
    local src=$1 dst=$2
    if [[ -L $dst ]]; then
        echo "skip (already linked): ${dst#"$TARGET_HOME"/}"
        return 0
    fi
    if [[ -e $dst ]]; then
        echo "backup: ${dst#"$TARGET_HOME"/} -> ${dst#"$TARGET_HOME"/}.bak"
        (( DRY_RUN )) || mv "$dst" "$dst.bak"
    fi
    echo "link: ${dst#"$TARGET_HOME"/}"
    if (( ! DRY_RUN )); then
        ln -s "$src" "$dst"
    fi
}

count=0
for f in "${FILES[@]}"; do
    dst="$TARGET_HOME/.${f##*/}"
    [ "$f" = "config/nvim/init.lua" ] && dst="$TARGET_HOME/config/nvim/init.lua"
    link_one "$REPO/$f" "$dst"
    ((count++))
done

echo "processed $count file(s), dry_run=$DRY_RUN"
if (( ! DRY_RUN )); then
    for f in "$TARGET_HOME"/.*; do
        [[ -L $f ]] && echo "$(basename "$f") is a symlink"
    done | sort
fi
exit 0
