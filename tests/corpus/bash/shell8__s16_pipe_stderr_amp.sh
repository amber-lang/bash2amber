#!/bin/bash
{ echo out; echo err >&2; } |& sed 's/^/got: /' | sort
ls /nonexistent_zz |& cat | wc -l
bash -c 'echo e1 >&2; echo o1' |& tr a-z A-Z
