#!/bin/bash
is_even() {
  if (( $1 % 2 == 0 )); then
    return 0
  fi
  return 1
}
if is_even 4; then echo "4 even"; fi
if ! is_even 5; then echo "5 odd"; fi
is_even 8 && echo "8 ok"
is_even 7 || echo "7 not even"
