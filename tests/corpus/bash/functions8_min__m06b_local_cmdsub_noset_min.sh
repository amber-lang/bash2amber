#!/bin/bash
f() { local x=$(false); echo "x=[$x]"; }
f
