#!/bin/bash
to_base() {
    local n=$1 b=$2 out="" digits=0123456789ABCDEF
    if (( n == 0 )); then echo 0; return; fi
    while (( n > 0 )); do
        out="${digits:$(( n % b )):1}$out"
        n=$(( n / b ))
    done
    echo "$out"
}
echo "$(to_base 255 2) $(to_base 255 16) $(to_base 255 8)"
echo "$(to_base 0 2) $(to_base 1000 7)"
echo "back: $(( 2#11111111 )) $(( 16#ff )) $(( 8#377 ))"
