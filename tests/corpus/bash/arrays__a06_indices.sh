sparse=(x y z)
unset 'sparse[1]'
echo "count: ${#sparse[@]}"
for i in ${!sparse[@]}; do echo "idx $i = ${sparse[$i]}"; done
sparse[7]=w
echo "keys: ${!sparse[*]}"
echo "len: ${#sparse[@]}"
