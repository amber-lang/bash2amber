cleanup() { echo bye; }
trap cleanup EXIT
echo hi
