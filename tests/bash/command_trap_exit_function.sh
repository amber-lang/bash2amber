cleanup() {
  echo "cleanup with status $?"
}
trap cleanup EXIT
echo main
exit 3
