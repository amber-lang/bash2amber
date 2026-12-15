#!/bin/bash
# Mini unit-test framework
PASS=0
FAIL=0
TESTS_RUN=0
LAST_MSG=""

function fail_msg() {
    LAST_MSG="$1"
    echo "  FAIL: $1"
}

assert_eq() {
    local expected="$1"
    local actual="$2"
    local label="${3:-assert_eq}"
    TESTS_RUN=$((TESTS_RUN + 1))
    if [ "$expected" == "$actual" ]; then
        PASS=$((PASS + 1))
        return 0
    fi
    FAIL=$((FAIL + 1))
    fail_msg "$label: expected '$expected', got '$actual'"
    return 1
}

assert_true() {
    TESTS_RUN=$((TESTS_RUN+1))
    if eval "$1"; then
        PASS=$((PASS+1))
    else
        FAIL=$((FAIL+1))
        fail_msg "assert_true failed: $1"
    fi
}

assert_contains() {
    TESTS_RUN=$((TESTS_RUN + 1))
    case "$2" in
        *"$1"*) PASS=$((PASS + 1)) ;;
        *) FAIL=$((FAIL + 1)); fail_msg "'$2' does not contain '$1'" ;;
    esac
}

summary() {
    echo "----"
    echo "ran=$TESTS_RUN passed=$PASS failed=$FAIL"
    if [ "$FAIL" -gt 0 ]; then
        echo "RESULT: FAILED"
        return 1
    fi
    echo "RESULT: OK"
    return 0
}

add() { echo $(( $1 + $2 )); }
upper() { printf '%s' "$1" | tr 'a-z' 'A-Z'; }
greet() { echo "hello, ${1:-world}"; }
divide() {
    if [ "$2" -eq 0 ]; then
        return 2
    fi
    echo $(( $1 / $2 ))
}

echo "suite: arithmetic"
assert_eq 5 "$(add 2 3)" "add 2 3"
assert_eq 0 "$(add -1 1)" "add -1 1"
assert_eq 7 "$(divide 21 3)" "divide 21 3"

divide 1 0
assert_eq 2 "$?" "divide by zero status"

echo "suite: strings"
assert_eq "ABC" "$(upper abc)" "upper"
assert_eq "hello, world" "$(greet)" "greet default"
assert_eq "hello, bob" "$(greet bob)" "greet bob"
assert_contains "ell" "hello" "contains ell"
assert_contains "xyz" "hello" "contains xyz"

echo "suite: truth"
assert_true "[ 3 -gt 2 ]"
assert_true "[[ -z '' ]]"
assert_true "false"
assert_eq "x" "y" "deliberate mismatch"

summary
exit $?
