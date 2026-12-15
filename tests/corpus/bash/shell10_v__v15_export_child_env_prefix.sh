#!/bin/bash
export GREET=hi
sh -c 'echo "child=$GREET"'
FOO=bar sh -c 'echo "prefix=$FOO"'
echo "parent FOO=${FOO-unset}"
