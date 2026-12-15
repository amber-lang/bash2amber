#!/bin/bash
parts=(red "dark blue" green)
printf -v csv '%s,' "${parts[@]}"
csv=${csv%,}
echo "$csv"
joined=$(IFS=' | '; echo "${parts[*]}")
echo "$joined"
IFS=:
echo "${parts[*]}"
echo "${parts[@]}"
