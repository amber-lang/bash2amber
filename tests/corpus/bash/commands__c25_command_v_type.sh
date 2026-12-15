#!/bin/bash
if command -v ls >/dev/null; then echo "ls found"; fi
if ! command -v definitely_not_a_cmd_xyz >/dev/null 2>&1; then echo "missing ok"; fi
type -t cd
type -t ls
