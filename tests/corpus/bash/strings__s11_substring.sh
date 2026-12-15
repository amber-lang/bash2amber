#!/bin/bash
s="abcdefgh"
echo "${s:2}"
echo "${s:1:3}"
echo "${s: -3}"
echo "${s:0:-2}"
