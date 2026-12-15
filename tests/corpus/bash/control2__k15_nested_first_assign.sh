flag=yes
if [ "$flag" = yes ]; then
  for i in 1 2; do
    if (( i == 2 )); then
      inner="from-loop-$i"
    fi
  done
  while [ -z "${later:-}" ]; do
    later=set
    deep=1
  done
fi
echo "inner=${inner:-unset}"
echo "later=${later:-unset} deep=${deep:-unset}"
