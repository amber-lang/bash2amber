#!/bin/bash
set -e
step() { echo "step $1"; [ "$1" != fail ]; }
step one && step two
echo "a"
step fail && echo "not printed"
echo "b"
