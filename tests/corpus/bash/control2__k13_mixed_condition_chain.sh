ok() { return 1; }
x="hello"
y=5
if ok && [[ -n $x ]] || (( y > 2 )); then
  echo "branch A"
else
  echo "branch B"
fi
if ok || [[ -z $x ]] || (( y > 10 )); then
  echo "branch C"
else
  echo "branch D"
fi
if (( y > 3 )) && [[ $x == h* ]] && ! ok; then
  echo "branch E"
fi
