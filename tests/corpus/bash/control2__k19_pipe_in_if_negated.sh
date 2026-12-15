if echo "abc123" | grep -q '[0-9]'; then
  echo "has digit"
fi
if ! printf 'x\n' | grep -q y; then
  echo "no y"
fi
if printf '%s\n' a b c | grep -c . >/dev/null && [[ $? -eq 0 ]]; then
  echo "count pipeline ok"
fi
if ! [[ "abc" == a* ]] || (( 3 > 2 )); then
  echo "mixed negation true"
fi
