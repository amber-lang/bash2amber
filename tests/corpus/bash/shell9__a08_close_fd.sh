#!/bin/bash
exec 3>&1
{ echo "visible"; echo "hidden" >&- ; } 2>/dev/null
echo "after" >&3
exec 3>&-
echo "done"
