#!/bin/bash
need() { command -v "$1" >/dev/null 2>&1 || { echo "missing $1"; return 1; }; }
need bash && echo "have bash"
need no_such_tool_xyz || echo "fallback used"
[ -d /nonexistent_dir_q ] || echo "no dir"
f() { [ "$1" = ok ] || exit 7; echo "f ok"; }
f ok
f bad || echo "not reached?"
echo "unreachable"
