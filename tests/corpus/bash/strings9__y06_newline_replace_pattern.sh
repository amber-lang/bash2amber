#!/bin/bash
s=$'a\nb\nc'
echo "${s//$'\n'/ }"
echo "${s//$'\n'/,}" | cat -A
