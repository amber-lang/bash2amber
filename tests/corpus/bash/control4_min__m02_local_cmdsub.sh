#!/bin/bash
f() { local x=$(false); echo "rc=$?"; }
f
