#!/bin/bash
root=$(mktemp -d)
mkdir -p "$root/one/two"
pushd "$root/one" >/dev/null
pushd two >/dev/null
echo "depth: $(dirs -v | wc -l)"
basename "$PWD"
popd >/dev/null
basename "$PWD"
popd >/dev/null
[ "$PWD" = "$OLDPWD" ] && echo "back"
rm -rf "$root"
