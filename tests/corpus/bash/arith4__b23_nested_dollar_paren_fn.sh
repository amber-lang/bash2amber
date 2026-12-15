#!/bin/bash
inc() { echo $(( $1 + 1 )); }
echo "$(inc $(inc $(inc 0)))"
x=$(( $(inc 4) * $(inc 1) ))
echo "x=$x"
