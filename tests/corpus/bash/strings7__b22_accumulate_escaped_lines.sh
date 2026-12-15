#!/bin/bash
out=""
for f in 'a"b' "c'd" 'e$f' 'g`h`'; do
    out+=$(printf '%q' "$f")" "
done
echo "$out"
eval "set -- $out"
for x in "$@"; do echo "<$x>"; done
