#!/bin/bash
v=""
echo "[${v:+set}] [${v+set}] [${v:-none}]"
w="x"
echo "[${w:+yes}]"
echo "${v:?must be set}" 2>/dev/null
echo "rc=$?"
echo "after"
