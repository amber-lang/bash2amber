#!/bin/bash
s="   padded text   "
t=${s##*[![:space:]]}
t=${s%%[[:space:]]*}
u=${s#"${s%%[![:space:]]*}"}
u=${u%"${u##*[![:space:]]}"}
echo "[$u]"
blank="   "
if [[ -z ${blank// /} ]]; then echo "blank"; fi
