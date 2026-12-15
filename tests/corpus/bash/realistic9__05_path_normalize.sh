#!/usr/bin/env bash
# Normalize a path without touching the filesystem: resolve . and .. and repeated slashes.

normalize() {
    local input=$1
    local absolute=0
    [[ $input == /* ]] && absolute=1

    local -a stack=()
    local IFS=/
    local part
    for part in $input; do
        case $part in
            ''|.) continue ;;
            ..)
                if (( ${#stack[@]} > 0 )) && [[ ${stack[-1]} != .. ]]; then
                    unset 'stack[-1]'
                elif (( ! absolute )); then
                    stack+=("..")
                fi
                ;;
            *) stack+=("$part") ;;
        esac
    done

    local out
    out=$(IFS=/; echo "${stack[*]}")
    if (( absolute )); then
        echo "/$out"
    elif [[ -z $out ]]; then
        echo "."
    else
        echo "$out"
    fi
}

dirname_of() {
    local p=$1
    p=${p%/}
    if [[ $p != */* ]]; then
        echo "."
    else
        echo "${p%/*}"
    fi
}

tests=(
    "/usr//local/./bin/../lib/"
    "a/b/../../../c"
    "./"
    "/../../etc/passwd"
    "foo/bar/baz/.."
)

for t in "${tests[@]}"; do
    printf '%-28s -> %-16s dir=%s\n' "$t" "$(normalize "$t")" "$(dirname_of "$t")"
done
