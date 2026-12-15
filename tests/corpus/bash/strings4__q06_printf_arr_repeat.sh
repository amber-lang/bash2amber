#!/bin/bash
items=(apple banana cherry)
printf '%s\n' "${items[@]}"
printf '%s-' "${items[@]}"; echo
printf '[%s]' "${items[@]}" "${items[0]}"; echo
printf '%s %s\n' "${items[@]}"
