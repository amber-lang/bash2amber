#!/bin/bash
base=$(mktemp -d)
mkdir "$base/one" "$base/two"
cd "$base/one" || exit 1
cd "$base/two" || exit 1
cd - >/dev/null
echo "now: $(basename "$PWD")"
pushd "$base/one" >/dev/null
echo "stack depth: $(dirs -v | wc -l)"
popd >/dev/null
echo "back: $(basename "$PWD") old: $(basename "$OLDPWD")"
rm -rf "$base"
