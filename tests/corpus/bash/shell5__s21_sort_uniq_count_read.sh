#!/bin/bash
printf 'b\na\nb\nc\nb\na\n' > items.txt
sort items.txt | uniq -c | while read -r cnt word; do
  echo "$word appears $cnt"
  [ "$cnt" -ge 2 ] && echo "  (repeated)"
done
