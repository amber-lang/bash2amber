#!/bin/bash
set -e
f() { x=$(false); echo "x=[$x]"; }
f
echo after
