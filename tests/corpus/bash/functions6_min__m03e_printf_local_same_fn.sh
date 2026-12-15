#!/bin/bash
f() { local t; printf -v t '%s' "val"; echo "[$t]"; }
f
