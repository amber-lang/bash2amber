#!/bin/bash
read_config() {
  local key value
  while IFS='=' read -r key value; do
    case $key in
      ''|\#*) continue ;;
    esac
    printf '%s -> %s\n' "$key" "$value"
  done < "$1"
}
cat > cfg.ini <<'CFG'
# comment
host=example
port=8080

CFG
read_config cfg.ini
rm -f cfg.ini
