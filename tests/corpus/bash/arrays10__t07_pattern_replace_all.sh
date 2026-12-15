#!/bin/bash
paths=(/usr/bin /usr/local/lib /opt/app)
fixed=("${paths[@]/#\/usr/\/mnt}")
echo "${fixed[@]}"
dirs=("${paths[@]//\//_}")
echo "${dirs[@]}"
