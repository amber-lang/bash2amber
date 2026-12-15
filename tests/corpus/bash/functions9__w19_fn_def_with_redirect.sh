#!/bin/bash
noisy() { echo "out"; echo "err" >&2; } 2>/dev/null
noisy
echo "rc=$?"
