#!/bin/bash
helper() { echo h; }
declare -F helper
declare -F nope || echo "no such"
