#!/bin/bash
x=hi
cat <<EOT
$(echo "$x")
EOT
