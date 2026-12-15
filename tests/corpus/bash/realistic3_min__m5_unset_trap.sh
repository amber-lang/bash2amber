set -u
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
echo "in $work" >/dev/null
