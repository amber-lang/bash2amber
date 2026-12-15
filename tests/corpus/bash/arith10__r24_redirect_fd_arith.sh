#!/bin/bash
fd=$((1 + 1))
echo "to stderr" >&$fd
echo "to stdout" >&$((fd - 1))
