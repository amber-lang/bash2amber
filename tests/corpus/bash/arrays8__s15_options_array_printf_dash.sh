#!/bin/bash
fmt=(-d)
width=5
fmt+=(-w "$width")
flags=()
[[ $width -gt 3 ]] && flags+=(-l)
printf '%s\n' "${fmt[@]}" "${flags[@]}"
printf '[%s]\n' "${#flags[@]}"
