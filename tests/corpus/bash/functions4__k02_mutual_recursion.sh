is_even() {
  if [ "$1" -eq 0 ]; then echo yes; return 0; fi
  is_odd $(( $1 - 1 ))
}
is_odd() {
  if [ "$1" -eq 0 ]; then echo no; return 1; fi
  is_even $(( $1 - 1 ))
}
for n in 0 3 4 7 10; do
  printf '%s: %s\n' "$n" "$(is_even "$n")"
done
