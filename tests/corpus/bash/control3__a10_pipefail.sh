#!/bin/bash
set -o pipefail
false | true
echo "rc1=$?"
echo hi | cat | grep -q hi
echo "rc2=$?"
set +o pipefail
false | true
echo "rc3=$?"
