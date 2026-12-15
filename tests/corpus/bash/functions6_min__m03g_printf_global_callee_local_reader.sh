#!/bin/bash
set_it() { printf -v "$1" '%s' "val"; }
f() { local t=old; set_it t; echo "[$t]"; }
f
