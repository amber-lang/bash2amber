#!/bin/bash
usage() {
    cat <<-USAGE
	Usage: tool [-f] FILE
	  -f  force
	USAGE
}
main() {
    if [[ $# -eq 0 ]]; then
        usage >&2
        return 2
    fi
    echo "file=$1"
}
main
echo "rc=$?"
main x.txt
