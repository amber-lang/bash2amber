#!/bin/bash
set -e
errors=0
note_error() { errors=$((errors + 1)); echo "error #$errors: $*" >&2; }
check() { [[ -n $1 ]] || note_error "empty value"; }
check "a"
check ""
check ""
echo "total errors: $errors"
