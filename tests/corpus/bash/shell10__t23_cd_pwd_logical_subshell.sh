#!/bin/bash
d=$(mktemp -d); mkdir -p "$d/a/b"
(cd "$d/a" && cd b && basename "$PWD")
basename "$PWD" | grep -c .
cd "$d/a" || exit 1
basename "$(pwd)"
