#!/bin/bash
f() { echo x; return 5; }
f | cat
echo "rc=$?"
