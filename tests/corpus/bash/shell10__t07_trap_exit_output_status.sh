#!/bin/bash
cleanup() { echo "cleanup rc=$?"; }
trap cleanup EXIT
work() { echo "working"; return 3; }
work
echo "after work"
exit 5
