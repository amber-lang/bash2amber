#!/bin/bash
# Tiny assertion framework with test registration
pass=0
fail=0
declare -a failures=()

assert_eq() {
    local expected=$1 actual=$2 msg=${3:-values differ}
    if [ "$expected" = "$actual" ]; then
        pass=$((pass + 1))
    else
        fail=$((fail + 1))
        failures+=("$msg: expected [$expected] got [$actual]")
    fi
}

assert_true() {
    if eval "$1"; then
        pass=$((pass + 1))
    else
        fail=$((fail + 1))
        failures+=("condition failed: $1")
    fi
}

test_string_ops() {
    local s="hello world"
    assert_eq "HELLO WORLD" "${s^^}" "uppercase"
    assert_eq "hello" "${s%% *}" "first word"
    assert_eq "11" "${#s}" "length"
    assert_true '[[ $s == hel* ]]'
}

test_arith() {
    assert_eq 7 $((3 + 4)) "addition"
    assert_eq 1 $((7 % 3 - 1 + 0)) "modulo"
    assert_eq 8 $((2 ** 3)) "power"
    assert_true '(( 5 > 3 ))'
}

test_arrays() {
    local -a a=(one two three)
    assert_eq 3 "${#a[@]}" "count"
    assert_eq "two three" "${a[*]:1}" "slice"
    assert_eq "" "${a[5]}" "missing index"
}

for t in test_string_ops test_arith test_arrays; do
    $t
done

echo "passed: $pass failed: $fail"
for f in "${failures[@]}"; do
    echo "FAIL $f"
done
[ "$fail" -eq 0 ]
