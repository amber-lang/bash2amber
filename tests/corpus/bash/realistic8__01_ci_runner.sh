#!/usr/bin/env bash
set -euo pipefail
# Minimal CI-like pipeline runner: stages with dependencies, skip flags, summary
declare -A STAGE_CMD=( [lint]="echo linting src" [build]="echo building app" [test]="echo testing; false" [package]="echo packaging" [deploy]="echo deploying" )
declare -A STAGE_NEEDS=( [lint]="" [build]="lint" [test]="build" [package]="build test" [deploy]="package" )
ORDER=(lint build test package deploy)
declare -A STATUS=()
SKIP_DEPLOY=1

run_stage() {
    local name=$1
    local dep
    for dep in ${STAGE_NEEDS[$name]}; do
        case ${STATUS[$dep]:-none} in
            ok) ;;
            *) STATUS[$name]="skipped(dep:$dep)"; return 0 ;;
        esac
    done
    if [[ $name == deploy && $SKIP_DEPLOY -eq 1 ]]; then
        STATUS[$name]="skipped(flag)"
        return 0
    fi
    echo "--> stage $name: ${STAGE_CMD[$name]}"
    if output=$(eval "${STAGE_CMD[$name]}" 2>&1); then
        STATUS[$name]=ok
    else
        STATUS[$name]="failed"
        echo "    output: $output" | sed 's/^/    /'
    fi
    echo "$output" | head -n 3
}

for s in "${ORDER[@]}"; do
    run_stage "$s"
done

echo "== summary =="
passed=0; failed=0; skipped=0
for s in "${ORDER[@]}"; do
    st=${STATUS[$s]}
    printf '%-10s %s\n' "$s" "$st"
    case $st in
        ok) ((passed++)) ;;
        failed) ((failed++)) ;;
        *) ((skipped++)) || true ;;
    esac
done
echo "passed=$passed failed=$failed skipped=$skipped"
[[ $failed -eq 0 ]] || exit 3
