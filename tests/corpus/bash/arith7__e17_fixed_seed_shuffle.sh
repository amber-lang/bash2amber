#!/bin/bash
rand_state=7
rnd() {
  rand_state=$(( (rand_state * 75 + 74) % 65537 ))
  RET=$rand_state
}
deck=(A B C D E F G H)
for (( i = ${#deck[@]} - 1; i > 0; i-- )); do
  rnd
  j=$(( RET % (i + 1) ))
  tmp=${deck[i]}; deck[i]=${deck[j]}; deck[j]=$tmp
done
echo "${deck[*]}"
