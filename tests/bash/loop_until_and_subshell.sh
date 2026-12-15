n=0
until [ $n -ge 3 ]; do
  echo "n=$n"
  n=$((n + 1))
done
(cd /tmp && pwd)
x=outer
(x=inner; echo "$x")
echo "$x"
