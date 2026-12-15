#!/bin/bash
kind() {
    case $1 in
        -h|--help) return 0 ;;
        -v|--verbose|--debug) return 3 ;;
        *) return 1 ;;
    esac
}
for a in -h --debug foo; do
    kind "$a"
    echo "$a -> $?"
done
