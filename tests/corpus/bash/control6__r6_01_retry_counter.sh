#!/bin/bash
attempts=0
max=4
flaky() {
  attempts=$((attempts + 1))
  [ "$attempts" -ge 3 ]
}
until flaky; do
  echo "attempt $attempts failed"
  if [ "$attempts" -ge "$max" ]; then echo "giving up"; break; fi
done
echo "done after $attempts"
