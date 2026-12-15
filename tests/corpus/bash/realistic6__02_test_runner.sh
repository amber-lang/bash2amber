#!/bin/bash
# Mini test runner over fake test functions
PASS=0; FAIL=0; SKIP=0
assert_eq() {
  if [ "$1" == "$2" ]; then return 0; fi
  echo "    expected [$2] got [$1]" >&2
  return 1
}
assert_contains() {
  case "$1" in *"$2"*) return 0 ;; esac
  echo "    '$1' does not contain '$2'" >&2
  return 1
}

test_upper() { assert_eq "$(echo abc | tr a-z A-Z)" "ABC"; }
test_len() { local s="hello world"; assert_eq "${#s}" 11; }
test_split() {
  local IFS=,
  local -a parts=( a,b,c )
  assert_eq "${#parts[@]}" 3
}
test_contains() { assert_contains "foobar" "oba"; }
test_broken() { assert_eq "x" "y"; }
test_skipped() { SKIP=$((SKIP + 1)); return 2; }
test_math() { assert_eq $(( (7 * 6) % 5 )) 2; }

run_test() {
  local name=$1
  echo -n "RUN  $name ... "
  $name
  case $? in
    0) echo "pass"; PASS=$((PASS+1)) ;;
    2) echo "skip" ;;
    *) echo "FAIL"; FAIL=$((FAIL+1)) ;;
  esac
}

for t in test_upper test_len test_split test_contains test_broken test_skipped test_math; do
  run_test "$t"
done

printf 'passed=%d failed=%d skipped=%d\n' "$PASS" "$FAIL" "$SKIP"
exit "$FAIL"
