false
echo "code: $?"
grep -q x /dev/null
rc=$?
echo "rc=$rc"
ls /nope 2>/dev/null || echo "failed with ${?}"
