arr=(a b c d e)
arr[$((j=2))]=Z
echo "${arr[*]} $j"
a=(x y)
[[ -v a[1] ]] && echo set1
[[ -v a[5] ]] || echo unset5
greet() { echo "hi $1"; }
export -f greet
bash -c 'greet child'
