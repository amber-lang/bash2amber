#!/bin/bash
printf '%b\n' 'a\tb\\n'
printf '%q\n' "hello world"
printf '%s|%s\n' "$(printf '%q' 'it works')" done
