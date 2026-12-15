#!/bin/bash
set -e
local_top() { local x; x=$(false); echo "x=[$x]"; }
local_top
echo after
