#!/bin/bash
mode=${1:-fast}
if [[ $mode == fast ]]; then
  opts=(-q --no-color)
else
  opts=(-v --color)
fi
echo "opts count: ${#opts[@]}"
printf 'opt=%s\n' "${opts[@]}"
