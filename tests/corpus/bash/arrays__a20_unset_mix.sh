stack=(one two three four)
unset 'stack[-1]'
echo "after pop: ${stack[*]} (${#stack[@]})"
stack+=(five)
unset stack
echo "unset: ${#stack[@]}"
stack=("${stack[@]:-none}")
echo "${stack[0]}"
