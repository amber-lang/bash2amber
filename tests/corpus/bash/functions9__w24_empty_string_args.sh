#!/bin/bash
count() { echo "argc=$# [$1][$2]"; }
count "" ""
count
count "" x
