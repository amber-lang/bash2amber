#!/bin/bash
write_conf() {
  local name=$1 port=$2
  cat > "$3" <<CONF
[server]
name = $name
port = $((port + 1))
path = /fixed
CONF
}
tmp=$(mktemp -d)
write_conf alpha 8000 "$tmp/a.conf"
while IFS= read -r line; do
  echo "conf: $line" | sed "s#$tmp#TMP#"
done < "$tmp/a.conf"
rm -rf "$tmp"
