#!/bin/bash
has_entry() {
  [[ " $LIST " == *" $1 "* ]]
}
LIST="red green blue"
for c in green pink blue; do
  if has_entry "$c"; then echo "$c yes"; else echo "$c no"; fi
done
until has_entry "pink"; do
  LIST+=" pink"
  echo "added"
done
echo "$LIST"
