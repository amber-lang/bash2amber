#!/bin/bash
echo "before"
exec > session.log 2>&1
echo "inside log"
ls -d session.log
echo "more inside"
exec 1>&2
cat session.log
