names=$(cat <<'LIST'
delta
alpha
charlie
bravo
LIST
)
sorted=()
while IFS= read -r n; do sorted+=("$n"); done <<< "$names"
echo "unsorted: ${sorted[*]}"
IFS=$'\n' sorted=($(sort <<< "$names"))
for s in "${sorted[@]}"; do echo "sorted: $s"; done
