#!/bin/bash
RED=$'\033[31m'
RESET=$'\033[0m'
msg="${RED}failed${RESET} step"
plain=${msg//$RED/}
plain=${plain//$RESET/}
echo "$plain"
echo "${#msg} ${#plain}"
