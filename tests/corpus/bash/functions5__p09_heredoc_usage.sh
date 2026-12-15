#!/bin/bash
PROG=tool
usage() {
  cat <<EOT
Usage: $PROG [options] <file>
  -v    verbose (level ${LEVEL:-1})
  -h    show help
EOT
}
show() {
  local label=$1
  cat <<-EOF
	== $label ==
	value: ${2:-none}
	EOF
}
usage
show first
show second "given value"
