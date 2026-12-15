#!/bin/bash
set -- one two three four
echo "${@:2}"
echo "${*:3:1}"
shift 2
echo "$# [$*]"
