#!/bin/bash
v=ok
echo "${v:?unset}"
echo "${w:-fallback}" "${v:+set}"
(echo "${w:?missing var}") 2>/dev/null
echo "rc=$?"
