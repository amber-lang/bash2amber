#!/bin/bash
set_it() { printf -v "$1" '%s' "val"; }
relay() { set_it "$1"; }
relay out
echo "[$out]"
