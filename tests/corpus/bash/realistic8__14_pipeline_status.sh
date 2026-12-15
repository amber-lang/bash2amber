#!/bin/bash
# Run a pipeline of small filters and inspect PIPESTATUS per stage
set -o pipefail
fail_on_third() {
    local n=0
    while IFS= read -r line; do
        n=$((n + 1))
        if (( n == 3 )); then
            echo "stage broke at $line" >&2
            return 4
        fi
        echo "$line"
    done
}
upper() { tr 'a-z' 'A-Z'; }

printf '%s\n' alpha beta gamma delta | upper | fail_on_third | sort
echo "rc=$?"
printf '%s\n' one two | upper | sort -r
echo "rc=$?"
printf '%s\n' x y z | fail_on_third > /dev/null 2>&1
echo "status: $?"
