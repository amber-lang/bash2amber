#!/bin/bash
echo() { printf 'wrapped: %s\n' "$*"; }
echo one
command echo two
builtin echo three
