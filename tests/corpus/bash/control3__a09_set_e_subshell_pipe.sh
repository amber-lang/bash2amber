#!/bin/bash
set -e
( false; echo "in subshell not reached" ) || echo "subshell failed caught"
x=$(false) || echo "cmdsub caught"
echo "ok after"
f() { return 3; }
f || echo "f returned $?"
echo "done"
