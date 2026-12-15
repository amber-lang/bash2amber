#!/bin/bash
fruits=(pear apple fig banana)
printf '%s\n' "${fruits[@]}" | sort | while read -r f; do
  echo "fruit=$f"
done
sorted=($(printf '%s\n' "${fruits[@]}" | sort))
echo "first=${sorted[0]} last=${sorted[-1]}"
