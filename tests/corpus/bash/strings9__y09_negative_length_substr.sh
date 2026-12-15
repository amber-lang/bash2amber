#!/bin/bash
s="abcdefgh"
echo "${s:0:-3}"
echo "${s: -4:-1}"
echo "${s:2:-6}|"
