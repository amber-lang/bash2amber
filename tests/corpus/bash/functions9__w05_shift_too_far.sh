#!/bin/bash
f() {
    shift 3
    echo "rest=$# first=$1"
}
f a b
echo "rc=$?"
f a b c d
echo "rc=$?"
