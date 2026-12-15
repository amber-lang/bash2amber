#!/bin/bash
work() {
    trap 'echo "leaving work"' RETURN
    echo "inside work $1"
    return 3
}
work a
echo "rc=$?"
