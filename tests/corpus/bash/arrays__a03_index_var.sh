nums=(10 20 30 40 50)
i=0
while [ $i -lt ${#nums[@]} ]; do
  echo "nums[$i]=${nums[i]}"
  i=$((i + 1))
done
echo "last: ${nums[-1]}"
echo "second last: ${nums[-2]}"
