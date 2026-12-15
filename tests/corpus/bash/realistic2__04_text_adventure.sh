#!/bin/bash
# Text adventure driven by a here-string of commands
ROOM="hall"
INVENTORY=()
MOVES=0
declare -A EXITS
EXITS[hall,north]="library"
EXITS[hall,east]="kitchen"
EXITS[library,south]="hall"
EXITS[kitchen,west]="hall"
EXITS[kitchen,down]="cellar"
declare -A ITEMS
ITEMS[library]="book"
ITEMS[kitchen]="knife lamp"
ITEMS[cellar]="key"

say() { printf '%s\n' "$*"; }

describe() {
    local items="${ITEMS[$ROOM]:-nothing}"
    say "You are in the $ROOM. You see: $items."
}

has_item() {
    local it
    for it in "${INVENTORY[@]}"; do
        [[ "$it" == "$1" ]] && return 0
    done
    return 1
}

take_item() {
    local item="$1"
    local here=" ${ITEMS[$ROOM]} "
    if [[ "$here" != *" $item "* ]]; then
        say "There is no $item here."
        return 1
    fi
    INVENTORY+=("$item")
    ITEMS[$ROOM]="$(echo "$here" | sed "s/ $item / /" | xargs)"
    say "Taken: $item"
}

go() {
    local dir="$1"
    local dest="${EXITS[$ROOM,$dir]}"
    if [ -z "$dest" ]; then
        say "You cannot go $dir."
        return 1
    fi
    if [ "$dest" = cellar ] && ! has_item lamp; then
        say "Too dark to go down."
        return 1
    fi
    ROOM=$dest
    MOVES=$((MOVES+1))
    describe
}

process() {
    local verb obj
    read -r verb obj <<< "$1"
    case $verb in
        go|walk) go "$obj" ;;
        take|get) take_item "$obj" ;;
        look) describe ;;
        inv)
            if [ ${#INVENTORY[@]} -eq 0 ]; then
                say "You carry nothing."
            else
                say "You carry: ${INVENTORY[*]}"
            fi ;;
        *) say "I do not understand '$verb'." ; return 2 ;;
    esac
}

describe
errs=0
while IFS= read -r cmd; do
    [ -z "$cmd" ] && continue
    say "> $cmd"
    process "$cmd" || errs=$((errs+1))
done <<'CMDS'
look
go east
take knife
take spoon
take lamp
go west
go north
take book
go south
go east
take lamp
go west
go east
go down
dance
inv
CMDS
say "moves=$MOVES errors=$errs"
say "final room: $ROOM"
exit $(( errs > 0 ? 1 : 0 ))
