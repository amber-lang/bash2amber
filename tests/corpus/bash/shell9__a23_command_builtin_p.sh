#!/bin/bash
command -p printf 'pfx %s\n' ok
builtin echo "builtin-echo"
command echo "command-echo" | tr a-z A-Z
echo_fn() { echo "fn:$*"; }
command echo_fn 2>/dev/null || echo "no-fn-via-command"
