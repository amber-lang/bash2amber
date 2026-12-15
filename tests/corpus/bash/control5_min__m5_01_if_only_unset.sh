#!/bin/bash
if [ "$1" = fast ]; then x=1; fi
echo "x=${x-unset}"
