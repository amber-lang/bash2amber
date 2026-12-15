#!/bin/bash
parts=(x y z)
(IFS=,; echo "${parts[*]}")
joined=$(IFS=-; printf '%s' "${parts[*]}")
echo "$joined"
