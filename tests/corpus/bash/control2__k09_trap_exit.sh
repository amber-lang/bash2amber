cleanup() {
  echo "cleanup called with status $?"
}
trap cleanup EXIT
tmp=$(mktemp -d)
echo "work in progress"
if [ -d "$tmp" ]; then
  rmdir "$tmp"
  echo "removed"
fi
exit 3
