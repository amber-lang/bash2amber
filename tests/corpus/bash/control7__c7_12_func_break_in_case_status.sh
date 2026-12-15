#!/bin/bash
find_first() {
  local want=$1 item
  for item in apple banana cherry date; do
    case $item in
      b*)
        if [ "$item" = "$want" ]; then
          echo "$item"
          return 0
        fi ;;
      c*|d*)
        if [ "$item" = "$want" ]; then
          echo "$item"
          return 3
        fi
        break ;;
    esac
  done
  return 1
}
for w in banana cherry date kiwi; do
  r=$(find_first "$w")
  s=$?
  echo "want=$w got=[$r] status=$s"
done
