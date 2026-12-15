#!/bin/bash
set_it() { printf -v "$1" '%s' "val"; }
f() { local t; set_it t; echo "[$t]"; }
f
