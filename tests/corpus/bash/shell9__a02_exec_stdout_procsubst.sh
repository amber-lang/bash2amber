#!/bin/bash
exec > >(sed 's/^/LOG: /')
echo "one"
echo "two" >&2
printf 'three\n'
