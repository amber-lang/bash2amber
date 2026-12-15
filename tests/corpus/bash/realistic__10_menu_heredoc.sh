#!/bin/bash
choices="1
2
x
3"
total=0
show_menu() {
    echo "--- menu ---"
    echo "1) add 10"
    echo "2) add 5"
    echo "3) show"
}
while IFS= read -r choice; do
    case "$choice" in
        1) total=$((total + 10)) ;;
        2) total=$((total + 5)) ;;
        3) echo "total is $total" ;;
        *) echo "invalid choice: $choice" ;;
    esac
done <<< "$choices"
show_menu
echo "final: $total"
