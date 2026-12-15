#!/bin/bash
echo $((010)) $((0x1F)) $((2#101)) $((8#17)) $((036))
printf '%d %d\n' 0x10 010
printf '%d\n' "'A"
v=$((16#ff))
printf 'v=%d hex=%x oct=%o\n' "$v" "$v" "$v"
