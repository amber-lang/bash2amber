#!/bin/bash
tmpl='Dear NAME, your order ORDER ships on DATE.'
NAME="Bob"; ORDER="#42"; DATE="Monday"
out=$tmpl
out=${out/NAME/$NAME}
out=${out/ORDER/$ORDER}
out=${out/DATE/$DATE}
echo "$out"
