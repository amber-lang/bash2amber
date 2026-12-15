f="$(mktemp -d)/data.txt"
printf '%s\n' "first line" "second" "" "fourth item" > "$f"
mapfile -t lines < "$f"
echo "count=${#lines[@]}"
for i in "${!lines[@]}"; do echo "$i: [${lines[$i]}]"; done
readarray -t rest < <(tail -n 2 "$f")
echo "rest=${#rest[@]} last=${rest[-1]}"
rm -f "$f"
