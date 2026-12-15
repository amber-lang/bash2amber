#!/bin/bash
show_menu() {
  echo "1) list"
  echo "2) quit"
}
while read -r choice; do
  case "$choice" in
    1) echo "listing" ;;
    2) echo "bye"; break ;;
    *) echo "invalid: $choice" ;;
  esac
done <<EOM
1
x
2
1
EOM
show_menu
