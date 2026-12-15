#!/bin/bash
queue=(job1 job2 job3)
while (( ${#queue[@]} > 0 )); do
  head=${queue[0]}
  queue=("${queue[@]:1}")
  echo "processing $head, left ${#queue[@]}"
  if [[ $head == job2 ]]; then queue+=(job4); fi
done
