if [ "${MODE:-fast}" = fast ]; then
  helper() { echo "fast helper $1"; }
else
  helper() { echo "slow helper $1"; }
fi
helper one
MODE=slow
if [ "$MODE" = slow ]; then
  helper() { echo "slow helper $1"; }
fi
helper two
