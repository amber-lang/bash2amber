#!/bin/bash
if ! [ -f /nonexistent_file_abc ]; then echo "missing"; fi
! false && echo "neg false is true"
if ! true; then echo "bad"; else echo "good"; fi
x=""
if [ ! -n "$x" ]; then echo "empty"; fi
! grep -q zzz <<< "abc"; echo "status=$?"
