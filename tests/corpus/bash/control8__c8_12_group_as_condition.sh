#!/bin/bash
if { echo one; false; }; then
  echo "yes"
else
  echo "group failed"
fi
if ( cd /tmp && [ -d . ] ); then echo "subshell ok"; fi
if ! { [ 1 -eq 2 ]; }; then echo "negated group"; fi
