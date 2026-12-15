#!/bin/bash
label() {
    case $1 in
        1) echo "one" ;;
        2) echo "two words" ;;
        *) echo "" ;;
    esac
}
echo "A:${x:-$(label 1)}"
echo "B:${x:-$(label 3)}:"
echo "C:$(label 2 | tr ' ' _)"
echo "D:${#$(label 2)}" 2>/dev/null
echo "E:$(label 2)$(label 1)"
