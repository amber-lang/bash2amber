#!/bin/bash
nosuch_cmd_qq | cat
echo "rc=$?"
echo ok | nosuch_cmd_qq 2>/dev/null
echo "rc2=$?"
