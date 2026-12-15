#!/bin/bash
hosts=("web 1" "db primary" "cache")
printf '%s\n' "${hosts[@]}"
printf '[%s]' "${hosts[@]}"
printf '\n'
printf '%-8s|%s\n' "${hosts[0]}" "${hosts[2]}"
