#!/bin/bash
# Calculator REPL driven by a here-doc
declare -a stack=()
mem=0
errors=0

push() { stack+=("$1"); }
pop() {
    if [ ${#stack[@]} -eq 0 ]; then
        echo "stack underflow" >&2
        return 1
    fi
    REPLY=${stack[-1]}
    unset 'stack[-1]'
    return 0
}

apply() {
    local op=$1 a b
    pop || return 1; b=$REPLY
    pop || return 1; a=$REPLY
    case $op in
        +) push $((a + b)) ;;
        -) push $((a - b)) ;;
        '*') push $((a * b)) ;;
        /)
            if [ "$b" -eq 0 ]; then
                echo "division by zero" >&2
                return 2
            fi
            push $((a / b)) ;;
        %) push $((a % b)) ;;
    esac
}

while read -r tok; do
    case $tok in
        ''|'#'*) continue ;;
        [0-9]*|-[0-9]*) push "$tok" ;;
        [-+*/%])
            if ! apply "$tok"; then
                errors=$((errors + 1))
            fi ;;
        m+) pop && mem=$((mem + REPLY)) ;;
        mr) push "$mem" ;;
        p) echo "top: ${stack[-1]:-empty} depth=${#stack[@]}" ;;
        q) break ;;
        *) echo "unknown token: $tok"; errors=$((errors + 1)) ;;
    esac
done <<'INPUT'
3
4
+
# comment line
10
*
2
/
0
p
mr
5
-
p
m+
mr
+
p
q
7
INPUT
echo "errors=$errors mem=$mem stack=(${stack[*]})"
