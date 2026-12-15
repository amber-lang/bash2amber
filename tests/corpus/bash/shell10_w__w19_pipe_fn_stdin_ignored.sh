#!/bin/bash
noin() { echo "fixed"; }
echo "ignored" | noin
noin < /dev/null
