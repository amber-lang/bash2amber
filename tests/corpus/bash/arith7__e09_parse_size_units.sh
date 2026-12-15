#!/bin/bash
to_bytes() {
  local v=$1
  case $v in
    *kb) echo $(( ${v%kb} * 1024 )) ;;
    *mb) echo $(( ${v%mb} * 1024 * 1024 )) ;;
    *[0-9]) echo "$v" ;;
    *) echo "bad:$v" ;;
  esac
}
for s in 12kb 3mb 512 7gb; do
  echo "$s => $(to_bytes "$s")"
done
