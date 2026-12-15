#!/bin/bash
set_it() { printf -v "$2" '%s' "val"; }
relay() { local tmp; set_it x tmp; printf -v "$2" '<%s>' "$tmp"; }
relay "" out
echo "[$out]"
