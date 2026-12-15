#!/bin/bash
flags=6
if (( flags & 2 )); then echo "b1"; fi
if (( flags & 1 )); then echo "b0"; else echo "no b0"; fi
