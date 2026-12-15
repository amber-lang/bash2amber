#!/bin/bash
mask() { local v=$1; (( v &= 0x7 )); echo "$v"; }
mask 29
