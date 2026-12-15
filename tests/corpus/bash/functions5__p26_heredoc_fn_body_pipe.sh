#!/bin/bash
emit_csv() {
  local rows=$1
  cat <<CSV
id,name,score
$(for i in $(seq 1 "$rows"); do echo "$i,item$i,$((i * 10))"; done)
CSV
}
emit_csv 3 | awk -F, 'NR>1 { s += $3 } END { print "total", s }'
emit_csv 2 | head -n 2
