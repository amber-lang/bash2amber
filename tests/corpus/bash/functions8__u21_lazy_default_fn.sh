#!/bin/bash
fallback() { echo "computed"; }
note() { echo "note-called" >&2; }
val=${OVERRIDE:-$(fallback)}
echo "val=$val"
OVERRIDE=given
val=${OVERRIDE:-$(fallback)}
echo "val=$val"
