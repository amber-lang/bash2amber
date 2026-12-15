#!/bin/bash
PREFIX="app"
SEP=":"
LEVEL=2
declare -a TAGS=(alpha beta)

make_key() {
  local name=$1
  echo "${PREFIX}${SEP}${name}${SEP}${LEVEL}"
}
tag_list() {
  local IFS=,
  echo "${TAGS[*]}"
}
show() {
  local k
  k=$(make_key "$1")
  echo "key=$k tags=$(tag_list)"
}
show users
LEVEL=5
show orders
