#!/bin/bash
set -- a b c d e
echo "${@:2}"
echo "${@: -1}"
echo "${*:2:2}"
printf '[%s]' "${@:1:2}"; echo
