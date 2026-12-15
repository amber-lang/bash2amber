#!/bin/bash
suf=".log"
for f in app.log app.txt server.log.log; do
  echo "${f%$suf}"
  [[ $f == *"$suf" ]] && echo "  ends-with-log"
done
