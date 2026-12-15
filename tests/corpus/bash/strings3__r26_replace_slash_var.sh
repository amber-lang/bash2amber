#!/bin/bash
p="a/b/c/d"
echo "${p//\//-}"
pat="/"
echo "${p//$pat/_}"
echo "${p//\//}"
