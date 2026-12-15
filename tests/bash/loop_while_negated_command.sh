n=0
while ! [ -f done.flag ]; do
  n=$((n+1))
  if [ $n -ge 3 ]; then touch done.flag; fi
done
rm -f done.flag
echo $n
