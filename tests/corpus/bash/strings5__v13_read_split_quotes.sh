#!/bin/bash
line='one "two three" four\ five'
eval "set -- $line"
for a in "$@"; do echo "<$a>"; done
read -r a b c <<< "$line"
echo "$a|$b|$c"
