set -u
work=abc
trap 'echo "bye $work"' EXIT
