#!/bin/bash
unset u
e=""
echo "${u:-def1}"
echo "${e:-def2}"
echo "${e-def3}"
x=val
echo "${x:-def4}" "${x:+alt}" "${u:+alt}"
echo "[${u:-}]"
