#!/bin/bash
f() { local x; x=$(false); echo "rc=$?"; }
f
