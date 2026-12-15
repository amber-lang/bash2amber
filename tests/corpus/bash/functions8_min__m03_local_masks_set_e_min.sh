#!/bin/bash
set -e
f() { local x=$(false); echo "x=[$x]"; }
f
echo after
