#!/bin/bash
# Summarize differences between two text files: counts of added, removed and changed lines
old=$(mktemp); new=$(mktemp)
trap 'rm -f "$old" "$new"' EXIT

printf '%s\n' alpha beta gamma delta epsilon zeta > "$old"
printf '%s\n' alpha BETA gamma delta eta zeta theta > "$new"

added=0 removed=0 same=0
while IFS= read -r line; do
    case $line in
        '<'*) removed=$((removed + 1)); echo "- ${line:2}" ;;
        '>'*) added=$((added + 1));   echo "+ ${line:2}" ;;
        *)    same=$((same + 1)) ;;
    esac
done < <(diff "$old" "$new")

echo "summary: +$added -$removed unchanged=$same"
common=$(comm -12 <(sort "$old") <(sort "$new") | wc -l)
echo "common lines: $common"
only_old=$(comm -23 <(sort "$old") <(sort "$new") | tr '\n' ' ')
echo "only in old: ${only_old% }"
if diff -q "$old" "$new" >/dev/null; then
    echo "identical"
else
    echo "differ (exit $?)"
fi
