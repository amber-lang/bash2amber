#!/bin/bash
set -u
names=(ann bob)
idx=5
echo "${names[idx]:-none}"
echo "${names[1]:-none}"
echo "${#names[@]} ${names[*]:-empty}"
e=()
echo "${e[*]:-empty}"
