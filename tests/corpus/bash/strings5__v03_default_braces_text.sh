#!/bin/bash
unset x
echo "${x:-a}b}"
echo "${x:-{}}"
y=""
echo "${y:-'quoted default'}"
echo "${x:+alt}|${y-none}|"
