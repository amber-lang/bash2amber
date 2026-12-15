#!/bin/bash
# Release checklist verifier on a temp repo-like tree
set -u
work=$(mktemp -d)
cd "$work" || exit 1
mkdir -p docs src
printf 'Version: 1.4.0\n' > VERSION
printf '# Changelog\n\n## 1.4.0\n- fixed bugs\n' > CHANGELOG.md
printf 'print("hi")\n' > src/main.py
touch docs/README.md
rm -f LICENSE

failures=0
check() {
    local label=$1; shift
    if "$@" >/dev/null 2>&1; then
        printf '[PASS] %s\n' "$label"
    else
        printf '[FAIL] %s\n' "$label"
        failures=$((failures + 1))
    fi
}

check "VERSION file exists" test -f VERSION
check "changelog has entry" grep -q "^## $(cat VERSION | sed 's/Version: //')" CHANGELOG.md
check "LICENSE present" test -f LICENSE
check "docs dir not empty" test -n "$(ls -A docs)"
check "no TODO in src" bash -c '! grep -rn TODO src'
check "main.py has print" grep -q "print" src/main.py

version=$(sed -n 's/^Version: *//p' VERSION)
case "$version" in
    [0-9]*.[0-9]*.[0-9]*) echo "version format ok: $version" ;;
    *) echo "bad version: $version"; failures=$((failures + 1)) ;;
esac

if (( failures > 0 )); then
    echo "$failures check(s) failed"
    rm -rf "$work"
    exit 1
fi
echo "all checks passed"
rm -rf "$work"
