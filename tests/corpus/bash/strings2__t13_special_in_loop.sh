#!/bin/bash
items=('x*y' 'a?b' '{1,2}' '$v' 'q"t' 'b\s')
for it in "${items[@]}"; do
  copy="$it"
  copy="<$copy>"
  echo "$copy"
done
