#!/bin/bash
f() { return 3; }
echo "got $(f; echo $?)"
