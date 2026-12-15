arr=()
echo "start: ${#arr[@]}"
arr+=("one")
arr+=("two three")
arr+=(four)
echo "${#arr[@]}"
for x in "${arr[@]}"; do echo "[$x]"; done
