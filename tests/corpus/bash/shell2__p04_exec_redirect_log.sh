#!/bin/bash
exec >log.txt 2>&1
echo "first"
echo "second" >&2
ls log.txt >/dev/null
