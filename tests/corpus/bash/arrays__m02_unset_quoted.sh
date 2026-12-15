arr=(x y z)
unset 'arr[1]'
echo "${#arr[@]}"
