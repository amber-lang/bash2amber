count=0
until (( count >= 3 )) || [[ "$stop" == yes ]]; do
  count=$((count + 1))
  stop=$( (( count == 2 )) && echo yes || echo no )
  echo "count=$count stop=$stop"
done
echo "final count=$count stop=$stop"
