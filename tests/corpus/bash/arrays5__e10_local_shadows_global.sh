#!/bin/bash
items=(global1 global2)
show() {
  local items=(local1 local2 local3)
  echo "inside: ${#items[@]} ${items[*]}"
}
show
echo "outside: ${#items[@]} ${items[*]}"
