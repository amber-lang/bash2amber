#!/bin/bash
# dependency checker: reports which required commands are present
required=(sh awk definitely-not-a-cmd-xyz sed)
missing=0
check() {
    local cmd=$1
    if command -v "$cmd" >/dev/null 2>&1; then
        printf 'ok      %s\n' "$cmd"
    else
        printf 'MISSING %s\n' "$cmd"
        return 1
    fi
}
for c in "${required[@]}"; do
    check "$c" || missing=$((missing + 1))
done
if [ "$missing" -gt 0 ]; then
    echo "$missing missing"
    exit "$missing"
fi
echo "all good"
