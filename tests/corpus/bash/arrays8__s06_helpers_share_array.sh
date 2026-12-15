#!/bin/bash
queue=()
enqueue() { queue+=("$1"); }
dequeue() {
  if [ ${#queue[@]} -eq 0 ]; then return 1; fi
  DEQ="${queue[0]}"
  queue=("${queue[@]:1}")
}
enqueue job1
enqueue "job two"
enqueue job3
while dequeue; do
  echo "run: $DEQ (left ${#queue[@]})"
  if [ "$DEQ" = job1 ]; then enqueue retry1; fi
done
echo "done ${#queue[@]}"
