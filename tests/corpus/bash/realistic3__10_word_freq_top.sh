#!/bin/bash
# word frequency top-N with mapfile and printf
text="The quick brown fox. The lazy dog! the fox? A dog, a fox, the end."
mapfile -t words < <(tr -cs 'A-Za-z' '\n' <<< "$text" | tr 'A-Z' 'a-z' | grep -v '^$')
declare -A freq
for w in "${words[@]}"; do
    ((freq[$w]++))
done
mapfile -t lines < <(for k in "${!freq[@]}"; do printf '%d %s\n' "${freq[$k]}" "$k"; done | sort -k1,1nr -k2,2)
top=3
for ((i = 0; i < top && i < ${#lines[@]}; i++)); do
    read -r n w <<< "${lines[i]}"
    printf '%-6s %3d\n' "$w" "$n"
done
echo "unique=${#freq[@]} total=${#words[@]}"
printf -v summary '%s/%s' "${#freq[@]}" "${#words[@]}"
echo "ratio $summary"
