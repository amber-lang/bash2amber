#!/bin/bash
w=12
printf '%*s\n' "$w" "right"
printf '%-*s|\n' 8 "left"
printf '%s\n' "$(printf '=%.0s' {1..10})"
