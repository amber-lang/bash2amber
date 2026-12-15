#!/bin/bash
command -v definitely_not_a_cmd_zz >/dev/null || { echo "missing tool"; }
command -v sh >/dev/null && echo "have sh"
need() { command -v "$1" >/dev/null 2>&1 || { echo "need $1" >&2; return 1; }; }
need zz_nope; echo "rc=$?"
need printf; echo "rc=$?"
