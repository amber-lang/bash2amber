#!/bin/bash
pat='[aeiou]'
s="education"
echo "${s//$pat/}"
echo "${s//[[:upper:]]/}"
