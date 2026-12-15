set -- -a -b val -c file1 file2
verbose=0
all=0
target=""
while getopts "ab:cv" opt; do
  case $opt in
    a) all=1 ;;
    b) target=$OPTARG ;;
    c) echo "flag c" ;;
    v) verbose=1 ;;
    *) echo "bad option" ;;
  esac
done
shift $((OPTIND - 1))
echo "all=$all target=$target verbose=$verbose"
echo "remaining: $# -> $*"
for f in "$@"; do echo "arg: $f"; done
