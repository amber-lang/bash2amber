#!/bin/bash
pad() { local s=$1 n=$2; printf '%s%s' "$s" "$(printf '%*s' $((n - ${#s})) '')"; }
echo "[$(pad ab 5)]"
echo "[$(pad toolongvalue 3)]"
