#!/bin/bash
classify() {
    case $1 in
        '') echo empty ;;
        -[0-9]*) echo "negative $(( $1 * -1 ))" ;;
        *[!0-9]*) echo "junk" ;;
        0?*) echo "leading-zero $(( 10#$1 ))" ;;
        *) echo "plain $(( $1 * 2 ))" ;;
    esac
}
for v in "" -5 12 abc 007 0 99; do
    classify "$v"
done
