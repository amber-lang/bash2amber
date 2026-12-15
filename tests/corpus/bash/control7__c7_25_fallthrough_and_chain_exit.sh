#!/bin/bash
step=0
run() {
  step=$((step + 1))
  case $1 in
    init) [ -d /nonexistent_dir_x ] && echo found || echo "no dir" ;;
    build) true ;;
    test) false ;;
  esac
}
for st in init build test; do
  run $st && echo "ok $st" || echo "fail $st"
done
echo "steps=$step"
run build; exit $?
