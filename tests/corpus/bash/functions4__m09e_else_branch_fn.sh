if [ 1 = 1 ]; then
  echo a
else
  helper() { echo "slow"; }
fi
helper
