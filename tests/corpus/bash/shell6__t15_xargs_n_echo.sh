#!/bin/bash
printf '%s\n' a b c d e | xargs -n 2 echo
printf '%s ' 1 2 3 4 | xargs echo "nums:"
printf 'x y z' | xargs -t echo > /dev/null
printf 'one\ntwo\n' | xargs -I % sh -c 'echo "item=%"'
