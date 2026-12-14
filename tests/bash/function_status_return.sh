check() {
  if [ "$1" = "bad" ]; then
    echo "error: bad input" >&2
    return 1
  fi
  echo "ok: $1"
}
check good
check bad || echo "check failed"
set -e
echo end
exit 3
