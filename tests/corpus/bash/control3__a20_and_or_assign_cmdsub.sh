#!/bin/bash
count=$(echo abc | wc -c) && echo "count=$count"
val=$(false) || val=default
echo "val=$val"
[ -n "$HOME_NOPE" ] || HOME_NOPE=filled
echo "$HOME_NOPE"
test -d /nonexistent_zz && echo yes || echo no
