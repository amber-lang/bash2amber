#!/bin/bash
s=$'col1\tcol2\tcol3'
echo "${s//$'\t'/ | }"
echo "${s%%$'\t'*}"
first=$'head\nbody'
echo "${first%%$'\n'*}"
