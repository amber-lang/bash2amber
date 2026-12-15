arr=()
printf -v arr[0] "%s" zero
printf -v 'arr[1]' "%s" one
echo "${arr[0]} ${arr[1]}"
