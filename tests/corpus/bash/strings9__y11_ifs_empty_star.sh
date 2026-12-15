#!/bin/bash
set -- a b c
IFS=
echo "$*"
IFS=' '
echo "$*"
