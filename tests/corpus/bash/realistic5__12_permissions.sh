#!/bin/bash
# Convert octal modes to ls-style strings and back
mode_to_str() {
  local m=$1 out="" i shift_amt bits
  local chars=(r w x)
  for (( i = 2; i >= 0; i-- )); do
    bits=$(( (m >> (i * 3)) & 7 ))
    for (( j = 0; j < 3; j++ )); do
      if (( bits & (4 >> j) )); then
        out+=${chars[j]}
      else
        out+=-
      fi
    done
  done
  printf '%s\n' "$out"
}

str_to_mode() {
  local s=$1 m=0 idx
  for (( idx = 0; idx < 9; idx++ )); do
    if [ "${s:idx:1}" != "-" ]; then
      m=$(( m | (1 << (8 - idx)) ))
    fi
  done
  printf '%04o\n' "$m"
}

for m in 0755 0644 0600 0777 0000 0751; do
  s=$(mode_to_str $((8#${m#0})))
  back=$(str_to_mode "$s")
  echo "$m  $s  $back"
done

umask_val=022
printf 'default file: %04o\n' $(( 0666 & ~umask_val ))
printf 'default dir:  %04o\n' $(( 0777 & ~umask_val ))
