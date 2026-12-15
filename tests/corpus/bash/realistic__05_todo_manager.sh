#!/usr/bin/env bash
TODO_FILE=$(mktemp)
add_item() {
    local text="$1"
    local id
    id=$(( $(wc -l < "$TODO_FILE") + 1 ))
    echo "$id|open|$text" >> "$TODO_FILE"
    echo "added #$id"
}
complete_item() {
    local id=$1
    sed -i.bak "s/^$id|open|/$id|done|/" "$TODO_FILE"
    rm -f "$TODO_FILE.bak"
    echo "completed #$id"
}
list_items() {
    local line
    while IFS='|' read -r id status text; do
        mark=" "
        [[ $status == done ]] && mark="x"
        printf '[%s] %s. %s\n' "$mark" "$id" "$text"
    done < "$TODO_FILE"
}
add_item "buy milk"
add_item "write report"
add_item "call mom"
complete_item 2
list_items
echo "open count: $(grep -c '|open|' "$TODO_FILE")"
rm -f "$TODO_FILE"
