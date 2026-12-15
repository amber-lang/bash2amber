#!/bin/bash
# Contact book: add, search by any field, delete and list, with associative arrays
declare -A phone email
declare -a order=()

add() {
    local name=$1 p=$2 e=$3
    if [[ -n ${phone[$name]:-} ]]; then
        echo "exists: $name" >&2
        return 1
    fi
    phone[$name]=$p
    email[$name]=$e
    order+=("$name")
}

remove() {
    local name=$1 new=() x
    unset 'phone[$name]' 'email[$name]'
    for x in "${order[@]}"; do
        [[ $x != "$name" ]] && new+=("$x")
    done
    order=("${new[@]}")
}

search() {
    local q=${1,,} n
    for n in "${order[@]}"; do
        local hay="${n,,} ${phone[$n]} ${email[$n],,}"
        if [[ $hay == *"$q"* ]]; then
            printf '%-8s %-12s %s\n' "$n" "${phone[$n]}" "${email[$n]}"
        fi
    done
}

add "Ada" "555-0101" "ada@example.com"
add "Grace" "555-0199" "grace@navy.example"
add "Linus" "555-0142" "linus@kernel.example"
add "Ada" "555-9999" "dup@example.com" || echo "duplicate rejected"

echo "search 'example':"
search example
echo "search '01':"
search 01
remove Grace
echo "after remove:"
for n in "${order[@]}"; do echo "  $n"; done
echo "count: ${#order[@]} keys: ${#phone[@]}"
search grace || echo "grace not found"
