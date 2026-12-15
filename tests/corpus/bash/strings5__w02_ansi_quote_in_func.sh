#!/bin/bash
show() { printf '[%s]\n' "$1"; }
show $'it\'s'
show $'a\x41\101\e[0m' | od -c | head -1
