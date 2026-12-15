#!/bin/bash
set -u
declared=1
if [[ -v declared ]]; then echo "declared set"; fi
if [[ ! -v undeclared_zz ]]; then echo "undeclared unset"; fi
x=""
if [[ -z ${x:-} ]]; then echo "x empty"; fi
