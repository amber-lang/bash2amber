set -e
check() {
  false
  echo "inside check after false"
}
if check; then
  echo "check passed"
else
  echo "check failed"
fi
false || echo "or branch"
false && echo "never"
echo "still running"
(false; echo "subshell continued") || echo "subshell failed"
echo "end"
