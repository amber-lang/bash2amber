#!/bin/bash
printf 'debug=1\nname=old\n' > conf.ini
tmp=$(mktemp)
sed 's/old/new/' conf.ini > "$tmp" && mv "$tmp" conf.ini
sed -i.bak 's/debug=1/debug=0/' conf.ini
cat conf.ini
ls conf.ini.bak >/dev/null && echo "backup ok"
