#!/bin/bash
v=abc
cat <<'EOT'
literal $v $(echo no) `echo no`
EOT
cat <<EOT
expanded $v $(echo yes) `echo tick`
EOT
