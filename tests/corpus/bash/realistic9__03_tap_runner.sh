#!/usr/bin/env bash
# Tiny TAP-producing test runner: discovers test_* functions automatically.

passed=0
failed=0
n=0

assert_eq() {
    local want=$1 got=$2 label=${3:-value}
    if [[ $want == "$got" ]]; then
        return 0
    fi
    printf '    # %s: want [%s] got [%s]\n' "$label" "$want" "$got"
    return 1
}

assert_status() {
    local want=$1; shift
    "$@" >/dev/null 2>&1
    local st=$?
    [ "$st" -eq "$want" ]
}

test_addition() {
    assert_eq 4 $((2 + 2)) "2+2"
}

test_string_upper() {
    local s=hello
    assert_eq HELLO "${s^^}" "upper"
}

test_array_len() {
    local a=(x y z)
    assert_eq 3 "${#a[@]}" "len"
}

test_failing_on_purpose() {
    assert_eq yes no "answer"
}

test_status_true() {
    assert_status 0 true
}

test_status_false() {
    assert_status 1 false
}

test_error_cmd() {
    assert_status 0 ls /definitely/missing/path
}

tests=$(compgen -A function | grep '^test_' | sort)
total=$(echo "$tests" | wc -l)
echo "1..$total"

for t in $tests; do
    ((n++))
    if $t; then
        echo "ok $n - $t"
        ((passed++))
    else
        echo "not ok $n - $t"
        ((failed++))
    fi
done

echo "# passed=$passed failed=$failed"
[ "$failed" -eq 0 ]
