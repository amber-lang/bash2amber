#!/bin/bash
export SHARED_V=abc
LOCAL_V=xyz
env GREETING=hey sh -c 'echo "$GREETING"'
bash -c 'echo "shared=$SHARED_V local=[$LOCAL_V]"'
