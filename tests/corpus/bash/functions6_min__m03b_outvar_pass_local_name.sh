#!/bin/bash
set_it() { printf -v "$1" '%s' "val"; }
relay() { local tmp; set_it "$1"; echo "tmp=[$tmp]"; }
relay tmp
echo "[$tmp]"
