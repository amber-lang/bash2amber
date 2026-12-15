#!/bin/bash
set -e
f() { [ 0 -gt 2 ]; echo inside; }
f
echo unreached
