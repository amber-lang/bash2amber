#!/bin/bash
ok=0
fail=0
record() {
    if [ "$1" -eq 0 ]; then
        ((ok++))
    else
        ((fail += $1))
    fi
}
check() { return $(( $1 % 3 )); }
for n in 3 4 5 6 7 9 10; do
    check "$n"
    record $?
done
echo "ok=$ok fail=$fail"
