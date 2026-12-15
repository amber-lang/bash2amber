#!/bin/bash
is_even() {
  (( $1 % 2 == 0 ))
}
is_word() {
  case "$1" in
    *[!a-zA-Z]*|'') return 1 ;;
    *) return 0 ;;
  esac
}
has_prefix() {
  [[ $1 == "$2"* ]]
}
for v in 4 7 10; do
  if ! is_even "$v"; then
    echo "$v is odd"
  else
    echo "$v is even"
  fi
done
for w in abc a1 ''; do
  if is_word "$w"; then echo "word:$w"; else echo "nonword:[$w]"; fi
done
if ! has_prefix hello he && has_prefix hello hel; then
  echo "prefix ok"
fi
