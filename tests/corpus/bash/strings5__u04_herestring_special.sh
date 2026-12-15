#!/bin/bash
msg='costs $5 & {braces}'
read -r first rest <<< "$msg"
echo "first=$first"
echo "rest=$rest"
cat <<< "$msg"
