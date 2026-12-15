#!/bin/bash
lines=$(printf 'ok\nerror: disk\nok\nwarn: cpu\nerror: net')
errors=""
count=0
while IFS= read -r l; do
  case $l in
    error:*) errors+="${l#error: }, "; (( count++ )) ;;
  esac
done <<< "$lines"
errors=${errors%, }
echo "$count errors: $errors"
if [[ $errors == *disk* && $count -eq 2 ]]; then echo "both"; fi
