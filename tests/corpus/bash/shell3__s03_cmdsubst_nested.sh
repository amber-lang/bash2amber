#!/bin/bash
x=$(echo "outer [$(echo "inner $(printf '%s' deep)")]")
echo "$x"
y=`echo "a \`echo b\` c"`
echo "$y"
