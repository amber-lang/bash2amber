#!/bin/bash
trap 'echo "bye $?"' EXIT
fail() { echo "failing: $1" >&2; exit "${2:-3}"; }
fail "disk" 9
echo "unreachable"
