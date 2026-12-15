#!/bin/bash
scan() {
  local items="$1" hit=""
  for it in $items; do
    case $it in
      skip*) continue ;;
      stop*) hit=$it; break ;;
    esac
    echo "saw $it"
  done
  echo "hit=[${hit:-none}]"
}
scan "a skip1 b stop c d"
scan "x y"
