#!/bin/bash
is_admin() { [[ $1 == root ]]; }
if is_admin "$1"; then echo yes; else echo no; fi
is_admin bob; echo "rc=$?"
is_admin root; echo "rc=$?"
