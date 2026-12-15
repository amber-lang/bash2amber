#!/bin/bash
fizzbuzz() {
    local i
    for ((i = 1; i <= $1; i++)); do
        if (( i % 15 == 0 )); then echo "FizzBuzz"
        elif (( i % 3 == 0 )); then echo "Fizz"
        elif (( i % 5 == 0 )); then echo "Buzz"
        else echo "$i"
        fi
    done
}
is_prime() {
    local n=$1 d
    (( n < 2 )) && return 1
    for (( d = 2; d * d <= n; d++ )); do
        (( n % d == 0 )) && return 1
    done
    return 0
}
fib() {
    local a=0 b=1 t n=$1
    for ((; n > 0; n--)); do
        t=$((a + b)); a=$b; b=$t
    done
    echo "$a"
}
fizzbuzz 15 | tr '\n' ' '; echo
primes=""
for n in $(seq 1 30); do
    if is_prime "$n"; then primes+="$n "; fi
done
echo "primes: ${primes% }"
echo "fib(20)=$(fib 20)"
printf 'fib(10)=%d\n' "$(fib 10)"
