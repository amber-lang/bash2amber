#!/bin/bash
commits=$(cat <<'EOF'
feat(parser): support nested blocks
fix(cli): exit 2 on bad flag
docs: clarify install steps
feat!: drop python 2 support
chore: bump deps
fix(parser): handle empty input
refactor(core): split lexer
feat(cli): add --quiet flag
EOF
)
re='^([a-z]+)(\(([^)]+)\))?(!)?: (.+)$'
declare -A groups
declare -A titles=([feat]="Features" [fix]="Bug fixes" [docs]="Documentation" [refactor]="Refactoring")
order=(feat fix docs refactor)
breaking=()
other=0
while IFS= read -r msg; do
    [[ -z $msg ]] && continue
    if [[ $msg =~ $re ]]; then
        type=${BASH_REMATCH[1]}
        scope=${BASH_REMATCH[3]}
        bang=${BASH_REMATCH[4]}
        subject=${BASH_REMATCH[5]}
        line="- ${scope:+**$scope**: }$subject"
        if [[ -n $bang ]]; then
            breaking+=("$subject")
        fi
        if [[ -n ${titles[$type]:-} ]]; then
            groups[$type]+="$line"$'\n'
        else
            (( other++ ))
        fi
    else
        echo "unparsed: $msg" >&2
        (( other++ ))
    fi
done <<< "$commits"

for t in "${order[@]}"; do
    [[ -z ${groups[$t]:-} ]] && continue
    echo "## ${titles[$t]}"
    printf '%s' "${groups[$t]}"
    echo
done
if (( ${#breaking[@]} )); then
    echo "## Breaking"
    for b in "${breaking[@]}"; do echo "- $b"; done
    echo
fi
echo "uncategorized: $other"
