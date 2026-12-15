#!/bin/bash
while read -r line; do echo "got: $line"; done < <(printf '%s\n' alpha)
