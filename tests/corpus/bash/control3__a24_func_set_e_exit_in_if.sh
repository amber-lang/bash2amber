#!/bin/bash
set -e
risky() { if [ "$1" = yes ]; then return 1; fi; echo "fine"; }
risky no
risky yes || echo "caught yes"
risky yes
echo "not reached"
