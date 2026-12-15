#!/bin/bash
false | cat
echo "ps=${PIPESTATUS[0]}"
