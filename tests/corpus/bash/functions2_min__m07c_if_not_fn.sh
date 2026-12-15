#!/bin/bash
f() { return 1; }
if ! f; then echo "negated true"; fi
