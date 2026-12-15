#!/bin/bash
log=$(printf '%s\n' \
  '10.0.0.1 GET /index 200' \
  '10.0.0.2 POST /api 500' \
  '10.0.0.1 GET /api 200' \
  '10.0.0.3 GET /missing 404')
code=500
errs=$(awk -v c="$code" '$4 == c { n++ } END { print n + 0 }' <<< "$log")
echo "errors($code)=$errs"
awk '{ hits[$1]++ } END { for (ip in hits) print ip, hits[ip] }' <<< "$log" | sort
fmt='{ printf "%-10s %s\n", $1, $3 }'
awk "$fmt" <<< "$log" | head -n 2
