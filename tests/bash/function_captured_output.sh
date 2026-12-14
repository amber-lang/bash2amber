max() {
  if [ "$1" -gt "$2" ]; then
    echo "$1"
  else
    echo "$2"
  fi
}
m=$(max 3 9)
echo "max is $m"
upper() {
  echo "$1" | tr a-z A-Z
}
u=$(upper hello)
echo "$u"
is_even() {
  (( $1 % 2 == 0 ))
}
if is_even 4; then echo "4 even"; fi
if is_even 5; then echo "5 even"; else echo "5 odd"; fi
