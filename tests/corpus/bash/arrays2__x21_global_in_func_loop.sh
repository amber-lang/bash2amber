#!/bin/bash
queue=(job1 job2)
add_job() {
  queue+=("$1")
}
process() {
  while [ ${#queue[@]} -gt 0 ]; do
    cur=${queue[0]}
    queue=("${queue[@]:1}")
    echo "processing $cur"
    if [[ $cur == job1 ]]; then add_job job3; fi
  done
}
process
echo "left ${#queue[@]}"
