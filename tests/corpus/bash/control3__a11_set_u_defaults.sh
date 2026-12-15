#!/bin/bash
set -u
: "${UNSET_A:=fallback}"
echo "$UNSET_A"
v=${MAYBE-none}
echo "$v"
echo "${#UNSET_A}"
set +u
echo "[$UNSET_B]"
