#!/bin/bash
count_errors() {
  grep -c ERROR "$1"
}
d=$(mktemp -d)
printf 'ERROR a\nok\nERROR b\n' > "$d/log"
n=$(count_errors "$d/log")
echo "errors=$n"
if errs=$(count_errors "$d/none" 2>/dev/null); then echo "ok $errs"; else echo "failed rc=$? errs=[$errs]"; fi
rm -rf "$d"
