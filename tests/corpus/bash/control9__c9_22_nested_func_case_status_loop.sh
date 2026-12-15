#!/bin/bash
check() {
  case $1 in
    ok) return 0 ;;
    warn) return 1 ;;
    *) return 2 ;;
  esac
}
for s in ok warn bad; do
  check "$s"
  rc=$?
  if [ $rc -eq 0 ]; then echo "$s good"; elif [ $rc -eq 1 ]; then echo "$s meh"; else echo "$s rc=$rc"; fi
done
check bad; echo "last=$?"
