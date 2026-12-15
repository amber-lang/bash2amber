#!/bin/bash
set -o pipefail
{ echo b; echo a; false; } | sort
echo "rc=$?"
{ echo b; echo a; } | sort | head -1
echo "rc2=$?"
