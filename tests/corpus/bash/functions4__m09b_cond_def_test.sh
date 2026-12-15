MODE=fast
if [ "$MODE" = fast ]; then
  helper() { echo "fast"; }
fi
helper
