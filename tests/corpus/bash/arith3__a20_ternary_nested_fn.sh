#!/bin/bash
sign() { local n=$1; echo $(( n > 0 ? 1 : n < 0 ? -1 : 0 )); }
for v in 4 -9 0; do echo "$v:$(sign $v)"; done
pick() { echo $(( $1 ? $2 : $3 )); }
pick 1 100 200
pick 0 100 200
