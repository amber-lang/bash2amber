#!/bin/bash
cd /no/such/dir/here 2>/dev/null || echo "cd failed"
cd "$(mktemp -d)" && pwd >/dev/null && echo "moved"
cd / && echo "root: $(pwd)"
