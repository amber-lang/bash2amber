#!/bin/bash
warn() { echo "warning: $*" >&2; }
warn "first"
{ echo "block out"; echo "block err" >&2; } 2>/dev/null
echo "visible" 1>&2
echo "stdout line"
