#!/bin/bash
to_cents() {
    local whole=${1%%.*} frac=${1#*.}
    frac=${frac}00
    frac=${frac:0:2}
    REPLY=$(( whole * 100 + 10#$frac ))
}
to_cents "12.5"; a=$REPLY
to_cents "0.07"; b=$REPLY
to_cents "3"; c=$REPLY
total=$(( a + b + c ))
printf 'a=%d b=%d c=%d\n' "$a" "$b" "$c"
printf 'total=%d.%02d\n' $(( total / 100 )) $(( total % 100 ))
