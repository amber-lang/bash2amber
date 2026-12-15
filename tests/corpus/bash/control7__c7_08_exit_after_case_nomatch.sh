#!/bin/bash
v=zzz
case $v in
  a) echo a ;;
  b) echo b ;;
esac
if [ "$?" -eq 0 ]; then
  echo "case no match gives zero"
fi
x=$(printf 'abc' | grep -c q)
echo "count=$x"
exit $?
