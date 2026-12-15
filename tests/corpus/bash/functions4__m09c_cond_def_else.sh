if true; then
  helper() { echo "fast"; }
else
  helper() { echo "slow"; }
fi
helper
