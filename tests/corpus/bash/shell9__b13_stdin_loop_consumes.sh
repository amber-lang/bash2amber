#!/bin/bash
printf '1\n2\n3\n4\n' | {
  while read -r x; do
    if [ "$x" -eq 2 ]; then
      read -r y; echo "skipped-to=$y"
    fi
    echo "x=$x"
  done
}
