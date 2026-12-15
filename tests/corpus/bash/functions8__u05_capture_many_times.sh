#!/bin/bash
counter=0
next_id() {
  counter=$((counter + 1))
  echo "id$counter"
}
wrap() { echo "[$1]"; }
line="$(next_id)-$(next_id)-$(wrap "$(next_id)")"
echo "$line"
echo "counter=$counter"
joined="$(wrap "$(wrap x)")$(next_id)"
echo "$joined"
echo "counter=$counter"
