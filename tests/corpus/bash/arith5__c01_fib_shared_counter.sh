#!/bin/bash
calls=0
fib() {
    calls=$((calls + 1))
    local n=$1
    if (( n < 2 )); then
        echo "$n"
        return
    fi
    local a b
    a=$(fib $((n - 1)))
    b=$(fib $((n - 2)))
    echo $((a + b))
}
for i in 0 1 5 8; do
    echo "fib($i)=$(fib $i)"
done
echo "calls=$calls"
