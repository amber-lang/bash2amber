#!/bin/bash
name_a=1; name_b=2; other=3
for v in "${!name_@}"; do echo "$v=${!v}"; done
echo "${!name_*}"
