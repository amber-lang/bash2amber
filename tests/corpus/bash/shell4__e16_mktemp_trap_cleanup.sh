#!/bin/bash
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"; echo cleaned' EXIT
echo data > "$tmpdir/f"
cat "$tmpdir/f"
[ -d "$tmpdir" ] && echo "exists before exit"
