if [ 1 = 2 ]; then
  echo a
else
  helper() { echo "slow"; }
fi
helper
