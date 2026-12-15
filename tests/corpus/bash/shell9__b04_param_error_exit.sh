#!/bin/bash
name=""
echo "before"
echo "${name:?name is required}" 2>/dev/null
echo "rc=$?"
echo "${other:-$(echo default-from-cmd)}"
set -u
echo "${undefined_var-unset-ok}"
echo "${undefined_var?must-be-set}" 2>/dev/null
echo "rc2=$?"
