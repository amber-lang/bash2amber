#!/bin/bash
list_items() {
    local IFS=' | '
    echo "items: ${*}"
    echo "arr: ${items[*]}"
}
items=(one "two three" four)
list_items "${items[@]}"
