#!/bin/sh
# Render a textual progress bar for a list of completed steps.

WIDTH=20

bar() {
    done_n=$1
    total=$2
    filled=$(( done_n * WIDTH / total ))
    empty=$(( WIDTH - filled ))
    pad=$(printf '%*s' "$filled" '')
    gap=$(printf '%*s' "$empty" '')
    printf '[%s%s] %3d%%\n' "$(echo "$pad" | tr ' ' '#')" "$gap" $(( done_n * 100 / total ))
}

steps="fetch unpack configure build test install"
total=0
for s in $steps; do
    total=$((total + 1))
done

n=0
for s in $steps; do
    n=$((n + 1))
    bar "$n" "$total"
    printf '  step %d/%d: %s\n' "$n" "$total" "$s"
done

ruler=$(printf '%*s' 10 '')
printf 'ruler:%s|\n' "${ruler// /-}"
printf 'padded:[%-8s][%8s]\n' ab cd
title="report"
printf '%s\n' "${title^}" "${title^^}"
