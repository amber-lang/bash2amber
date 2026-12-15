#!/bin/bash
sq() { return $(( $1 * $1 )); }
sq 3
echo "rc=$?"
sq 12
echo "rc=$?"
