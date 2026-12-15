#!/bin/bash
main() {
  local name=${1:-world}
  echo "hello $name"
  helper_done
}
helper_done() { echo "helper done"; }
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
