#!/bin/bash
# Check whether each step of a proposed word ladder changes exactly one letter
check_step() {
  local a=$1 b=$2 i diff=0
  [ "${#a}" -eq "${#b}" ] || return 1
  for (( i=0; i<${#a}; i++ )); do
    [ "${a:i:1}" != "${b:i:1}" ] && diff=$((diff+1))
  done
  [ "$diff" -eq 1 ]
}

dict_file=$(mktemp)
printf '%s\n' cold cord card ward warm word wore core bore >"$dict_file"

ladder=(cold cord card ward warm)
valid=1
for ((k = 0; k + 1 < ${#ladder[@]}; k++)); do
  from=${ladder[k]}; to=${ladder[k+1]}
  if check_step "$from" "$to"; then
    if grep -qx -- "$to" "$dict_file"; then
      echo "step $k ok: $from -> $to"
    else
      echo "step $k not in dictionary: $to"
      valid=0
    fi
  else
    echo "step $k invalid: $from -> $to"
    valid=0
  fi
done

bad=(cold core warm)
for w in "${bad[@]}"; do
  grep -qx "$w" "$dict_file" && echo "$w: in dict" || echo "$w: missing"
done
rm -f "$dict_file"
if [ $valid = 1 ]; then echo "ladder valid"; else echo "ladder invalid"; exit 1; fi
