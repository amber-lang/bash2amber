#!/bin/bash
mode=${1:-verbose}
if [ "$mode" = verbose ]; then
  cat <<MSG
Mode: $mode
Args: $#
MSG
else
  cat <<'MSG'
Mode: $mode (literal $#)
MSG
fi
