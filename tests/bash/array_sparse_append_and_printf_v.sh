a=(p q r)
unset 'a[1]'
a+=(t)
echo "${!a[*]} ${a[*]}"
arr=()
printf -v 'arr[1]' "%s" one
echo "${arr[1]}"
line="42 apples"
count=${line%% *}
echo "count=$count" a=~
