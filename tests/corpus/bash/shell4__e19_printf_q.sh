#!/bin/bash
val="it's a \"test\" \$HOME"
printf '%q\n' "$val"
printf '%q\n' "plain"
printf '%q ' one "two words" 'x*y'; echo
