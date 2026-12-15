#!/bin/bash
layer3() { printf '<%s>' "$@"; echo; }
layer2() { layer3 "$@" extra; }
layer1() { local -a copy=("$@"); layer2 "${copy[@]}"; }
words=("a b" c "d e f")
layer1 "${words[@]}"
