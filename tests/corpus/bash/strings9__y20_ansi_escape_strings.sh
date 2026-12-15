#!/bin/bash
bold=$'\e[1m'
reset=$'\e[0m'
s="${bold}title${reset}"
echo "$s" | cat -v
echo "${#s}"
