#!/bin/bash
if command -v ls >/dev/null; then echo "ls found"; fi
command -v no_such_cmd_xyz || echo "not found"
type -t echo
type -t if
f() { :; }
type -t f
command -v f
