#!/bin/bash
is_pal() {
    local s=$1
    if (( ${#s} < 2 )); then return 0; fi
    if [ "${s:0:1}" != "${s: -1}" ]; then return 1; fi
    is_pal "${s:1:${#s}-2}"
}
for w in racecar hello abba x ""; do
    if is_pal "$w"; then echo "$w: yes"; else echo "$w: no"; fi
done
