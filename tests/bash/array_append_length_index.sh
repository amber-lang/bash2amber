fruits=(apple banana cherry)
fruits+=(date)
echo "${fruits[@]}"
echo "${#fruits[@]}"
for i in "${!fruits[@]}"; do echo "$i: ${fruits[$i]}"; done
nums=(3 1 2)
total=0
for n in "${nums[@]}"; do total=$((total + n)); done
echo "total=$total"
