#!/bin/bash
cfg() { echo "${CFG_HOME:-/etc/app}"; }
: "${LABEL:=$(cfg)-main}"
echo "$LABEL"
unset LABEL
LABEL=${LABEL:-"none given"}
echo "[$LABEL]"
