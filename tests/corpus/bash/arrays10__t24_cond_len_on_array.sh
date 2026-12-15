#!/bin/bash
queue=(job1 job2)
if [[ ${#queue[@]} -gt 1 ]]; then
  echo "busy: ${#queue[@]}"
fi
[[ -n ${queue[0]} ]] && echo "first=${queue[0]}"
