#!/bin/bash
arr=(one two three four five)
printf '%s,' "${arr[@]:1:2}"; echo
printf '[%s]\n' "${arr[@]: -2}"
set -- a b c d
printf '<%s>' "${@:2}"; echo
