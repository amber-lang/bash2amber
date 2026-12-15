#!/bin/bash
emit() {
  cat
  echo "end of input"
}
emit <<'END'
line one
line two
END
x=$(emit <<EOT
inline $HOME_NOT_SET_X
EOT
)
echo "$x"
