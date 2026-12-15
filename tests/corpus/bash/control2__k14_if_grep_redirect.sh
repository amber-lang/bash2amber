tmp=$(mktemp -d)
cd "$tmp"
printf 'alpha\nbeta\ngamma\n' > words.txt
if grep -q beta words.txt 2>/dev/null; then
  echo "found beta"
fi
if grep -q delta words.txt 2>/dev/null; then
  echo "found delta"
else
  echo "no delta"
fi
if grep -q alpha missing.txt 2>/dev/null; then
  echo "impossible"
else
  echo "missing file handled"
fi
if ! grep -c gamma words.txt >/dev/null; then
  echo "bad"
else
  echo "count ok"
fi
