#!/bin/bash
buf=""
append() {
  buf+="$1"$'\n'
}
append "first"
append "second item"
printf '%s' "$buf"
echo "len=${#buf}"
